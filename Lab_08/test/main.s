.section __TEXT,__text
.global _main
.extern _gtk_init
.extern _gtk_window_new
.extern _gtk_window_set_title
.extern _gtk_widget_show_all
.extern _gtk_main
.extern _gtk_entry_new
.extern _gtk_button_new_with_label
.extern _gtk_container_add
.extern _gtk_box_new
.extern _gtk_box_pack_start
.extern _g_signal_connect_data
.extern _gtk_entry_get_text
.extern _printf

_main:
    // gtk_init(NULL, NULL)
    mov x0, #0
    mov x1, #0
    bl _gtk_init

    // window = gtk_window_new(GTK_WINDOW_TOPLEVEL)
    mov x0, #0
    bl _gtk_window_new
    mov x20, x0

    // gtk_window_set_title(window, "Остаток от деления")
    mov x0, x20
    ldr x1, =title_str
    bl _gtk_window_set_title

    // box = gtk_box_new(GTK_ORIENTATION_VERTICAL, 5)
    mov x0, #1
    mov x1, #5
    bl _gtk_box_new
    mov x21, x0

    // gtk_container_add(window, box)
    mov x0, x20
    mov x1, x21
    bl _gtk_container_add

    // entry1
    bl _gtk_entry_new
    mov x22, x0
    mov x0, x21
    mov x1, x22
    mov x2, #1
    mov x3, #1
    mov x4, #0
    bl _gtk_box_pack_start

    // entry2
    bl _gtk_entry_new
    mov x23, x0
    mov x0, x21
    mov x1, x23
    mov x2, #1
    mov x3, #1
    mov x4, #0
    bl _gtk_box_pack_start

    // Сохраняем entry1 и entry2 в массив
    ldr x0, =entry_array
    str x22, [x0]
    str x23, [x0, #8]

    // button
    ldr x0, =button_label_str
    bl _gtk_button_new_with_label
    mov x24, x0
    mov x0, x21
    mov x1, x24
    mov x2, #1
    mov x3, #1
    mov x4, #0
    bl _gtk_box_pack_start

    // g_signal_connect_data(button, "clicked", on_button_clicked, &entry_array, NULL, 0)
    mov x0, x24
    ldr x1, =clicked_str
    ldr x2, =on_button_clicked
    ldr x3, =entry_array
    mov x4, #0
    mov x5, #0
    bl _g_signal_connect_data

    // show and run
    mov x0, x20
    bl _gtk_widget_show_all
    bl _gtk_main
    ret

// --- Обработчик сигнала ---
on_button_clicked:
    // x0 = button, x1 = user_data = entry_array
    mov x2, x1
    ldr x0, [x2]        // entry1
    bl _gtk_entry_get_text
    mov x3, x0          // text1

    ldr x0, [x2, #8]    // entry2
    bl _gtk_entry_get_text
    mov x4, x0          // text2

    mov x1, x3
    mov x2, x4
    ldr x0, =format_str
    bl _printf
    ret

// --- Данные ---
.section __TEXT,__cstring
title_str:        .asciz "Остаток от деления"
button_label_str: .asciz "Вычислить остаток"
clicked_str:      .asciz "clicked"
format_str:       .asciz "Введено: %s, %s\n"

.section __DATA,__data
.align 3
entry_array: .quad 0, 0
