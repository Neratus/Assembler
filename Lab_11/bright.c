
#define STB_IMAGE_IMPLEMENTATION
#define STB_IMAGE_WRITE_IMPLEMENTATION
#include "stb_image.h"
#include "stb_image_write.h"
#include <immintrin.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

#include <emmintrin.h>

#include <emmintrin.h>

void adjust_brightness_sse(unsigned char* image, int width, int height, int channels, float factor) {
    const int total_pixels = width * height;
    const __m128 factor_vec = _mm_set1_ps(factor);
    const __m128 max_val = _mm_set1_ps(255.0f);

    for (int i = 0; i < total_pixels; ++i) {
        unsigned char* p = &image[i * channels];
        uint32_t original_pixel = *(uint32_t*)p;
        uint32_t result;

        __asm__ volatile (
            "movd %[pix], %%xmm0          \n\t"

            // из 8 бит в 16 бит
            "pxor %%xmm4, %%xmm4          \n\t"
            "punpcklbw %%xmm4, %%xmm0     \n\t"

            // из 16 бит в 32 бит
            "punpcklwd %%xmm4, %%xmm0    \n\t"

            // int32 в float
            "cvtdq2ps %%xmm0, %%xmm1      \n\t"

            // *= коэфф
            "mulps %[factor], %%xmm1      \n\t"

            // ограничение до 255
            "minps %[maxval], %%xmm1      \n\t"

            // float обратно в int32
            "cvtps2dq %%xmm1, %%xmm2     \n\t"

            // из 32 бит в 16 бит
            "packssdw %%xmm2, %%xmm2      \n\t"

            // из 16 бит в 8 бит с насыщением
            "packuswb %%xmm2, %%xmm2      \n\t"

            "movd %%xmm2, %[result]       \n\t"

            : [result]"=r"(result)
            : [pix]"r"(original_pixel),
              [factor]"x"(factor_vec),
              [maxval]"x"(max_val)
            : "xmm0", "xmm1", "xmm2", "xmm4"
        );

        *(uint32_t*)p = result;

        if (channels == 4) {
            p[3] = (original_pixel >> 24) & 0xFF;
        }
    }
}

int main() {
    char input_path[256];
    char output_path[256];
    float brightness;

    printf("Введите путь к изображению: ");
    scanf("%255s", input_path);
    printf("Введите коэффициент яркости (0.1-5.0): ");
    scanf("%f", &brightness);
    printf("Введите путь для сохранения: ");
    scanf("%255s", output_path);

    int width, height, channels;
    unsigned char* image = stbi_load(input_path, &width, &height, &channels, 0);
    if (!image) {
        printf("Ошибка загрузки изображения\n");
        return 1;
    }

    printf("Загружено изображение %dx%d, %d каналов\n", width, height, channels);

    if (channels == 3 || channels == 4) {
        adjust_brightness_sse(image, width, height, channels, brightness);
    } else {
        printf("Поддерживаются только RGB (3) и RGBA (4) изображения\n");
        stbi_image_free(image);
        return 1;
    }

    char* ext = strrchr(output_path, '.');
    int success = 0;

    if (ext) {
        if (strcmp(ext, ".png") == 0) {
            success = stbi_write_png(output_path, width, height, channels, image, width * channels);
        }
        else if (strcmp(ext, ".jpg") == 0 || strcmp(ext, ".jpeg") == 0) {
            success = stbi_write_jpg(output_path, width, height, channels, image, 90);
        }
        else if (strcmp(ext, ".bmp") == 0) {
            success = stbi_write_bmp(output_path, width, height, channels, image);
        }
    }

    if (!success) {
        printf("Ошибка сохранения изображения\n");
    } else {
        printf("Изображение успешно сохранено как %s\n", output_path);
    }

    stbi_image_free(image);
    return 0;
}
