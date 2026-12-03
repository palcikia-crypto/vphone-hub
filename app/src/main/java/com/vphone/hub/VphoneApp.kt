package com.vphone.hub

import android.app.Application

class VphoneApp : Application() {
    override fun onCreate() {
        super.onCreate()
        VmManager.init(this)
    }
}
