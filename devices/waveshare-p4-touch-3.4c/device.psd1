@{
    Name              = 'Waveshare ESP32-P4 WiFi6 Touch LCD 3.4C (800x800 round, 3.4-inch)'
    Slave             = 'esp32c6'
    P4Rev             = 'lt3'
    HasDisplay        = $true
    # The panel scans upside down with the board standing the normal way up.
    Rotate180         = $true
    FlashSize         = '16MB'
    SlaveOffset       = '0xB00000'
    SdkconfigFragment = 'sdkconfig.device'
    Bsp = @{
        Name      = 'waveshare/esp32_p4_wifi6_touch_lcd_xc'
        CmakeName = 'esp32_p4_wifi6_touch_lcd_xc'
        # 0.0.1 is the only release built on esp_lvgl_port; 2.x and 3.x use esp_lvgl_adapter.
        Version   = '0.0.1'
    }
}
