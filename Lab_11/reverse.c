#define STB_IMAGE_IMPLEMENTATION
#define STB_IMAGE_WRITE_IMPLEMENTATION
#include "stb_image.h"
#include "stb_image_write.h"
#include <immintrin.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

void horizontal_flip_sse(unsigned char* image, int width, int height, int channels) {
    const int row_size = width * channels;

    for (int y = 0; y < height; y++) {
        unsigned char* row = &image[y * row_size];

        for (int x = 0; x < width / 2; x++) {
            unsigned char* p1 = &row[x * channels];
            unsigned char* p2 = &row[(width - 1 - x) * channels];

            if (channels == 3) {
                uint32_t val1, val2;

                __asm__ volatile (
                    "movd (%[p1]), %%xmm0         \n\t"  // загружаем 4 байта из p1
                    "movd (%[p2]), %%xmm1         \n\t"  // загружаем 4 байта из p2
                    "movd %%xmm0, %[val1]         \n\t"  // сохраняем p1 в val1
                    "movd %%xmm1, %[val2]         \n\t"  // сохраняем p2 в val2
                    : [val1]"=r"(val1), [val2]"=r"(val2)
                    : [p1]"r"(p1), [p2]"r"(p2)
                    : "xmm0", "xmm1"
                );

                // маскируем и меняем 3 байта:
                uint32_t mask = 0x00FFFFFF;
                uint32_t alpha1 = val1 & 0xFF000000;
                uint32_t alpha2 = val2 & 0xFF000000;

                uint32_t rgb1 = val1 & mask;
                uint32_t rgb2 = val2 & mask;

                val1 = alpha1 | rgb2;
                val2 = alpha2 | rgb1;

                __asm__ volatile (
                    "movd %[val1], %%xmm0         \n\t"
                    "movd %[val2], %%xmm1         \n\t"
                    "movd %%xmm0, (%[p1])         \n\t"
                    "movd %%xmm1, (%[p2])         \n\t"
                    :
                    : [val1]"r"(val1), [val2]"r"(val2), [p1]"r"(p1), [p2]"r"(p2)
                    : "xmm0", "xmm1", "memory"
                );
            } else {
                // 4 канала — обмен 4 байт с SSE movd
                __asm__ volatile (
                    "movd (%[p1]), %%xmm0     \n\t"
                    "movd (%[p2]), %%xmm1     \n\t"
                    "movd %%xmm0, (%[p2])     \n\t"
                    "movd %%xmm1, (%[p1])     \n\t"
                    :
                    : [p1]"r"(p1), [p2]"r"(p2)
                    : "xmm0", "xmm1", "memory"
                );
            }
        }
    }
}

int main(void) {
    char input_path[256];
    char output_path[256];

    printf("Введите путь к изображению: ");
    scanf("%255s", input_path);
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
        horizontal_flip_sse(image, width, height, channels);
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

    if (!success)
        printf("Ошибка сохранения изображения\n");
    else
        printf("Негатив успешно сохранен как %s\n", output_path);

    stbi_image_free(image);
    return 0;
}