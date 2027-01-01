@{
    Name        = 'Waveshare ESP32-P4 WiFi6 Touch LCD 7B (1024x600 landscape, 7-inch)'
    Slave       = 'esp32c6'
    P4Rev       = 'v3'
    HasDisplay  = $true
    # The panel scans upside down with the board standing the normal way up.
    Rotate180   = $true
    FlashSize   = '16MB'
    SlaveOffset = '0xB00000'
    Bsp = @{
        Name      = 'waveshare/esp32_p4_wifi6_touch_lcd_7b'
        CmakeName = 'esp32_p4_wifi6_touch_lcd_7b'
        # 2.0.0 is the last release built on esp_lvgl_port; 3.x moved to esp_lvgl_adapter.
        Version   = '2.0.0'
    }
}
