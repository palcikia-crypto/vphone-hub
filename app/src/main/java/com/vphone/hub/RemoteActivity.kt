package com.vphone.hub

import android.annotation.SuppressLint
import android.os.Bundle
import android.view.View
import android.webkit.CookieManager
import android.webkit.WebChromeClient
import android.webkit.WebView
import android.webkit.WebViewClient
import android.widget.EditText
import androidx.appcompat.app.AppCompatActivity
import com.google.android.material.button.MaterialButton

class RemoteActivity : AppCompatActivity() {

    @SuppressLint("SetJavaScriptEnabled")
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        setContentView(R.layout.activity_remote)
        val address = findViewById<EditText>(R.id.remoteAddress)
        val web = findViewById<WebView>(R.id.remoteWeb)
        val prefs = getSharedPreferences(PREFS, MODE_PRIVATE)
        address.setText(prefs.getString(KEY_ADDR, ""))

        web.settings.apply {
            javaScriptEnabled = true
            domStorageEnabled = true
            mediaPlaybackRequiresUserGesture = false
            useWideViewPort = true
            loadWithOverviewMode = true
        }
        web.webChromeClient = WebChromeClient()
        web.webViewClient = WebViewClient()
        CookieManager.getInstance().setAcceptCookie(true)
        CookieManager.getInstance().setAcceptThirdPartyCookies(web, true)

        val preset = intent?.getStringExtra(EXTRA_URL)
        val startUrl = if (!preset.isNullOrBlank()) preset else prefs.getString(KEY_ADDR, "")
        if (!startUrl.isNullOrBlank()) {
            address.setText(startUrl)
            web.visibility = View.VISIBLE
            web.loadUrl(startUrl)
        }

        findViewById<MaterialButton>(R.id.btnConnect).setOnClickListener {
            val raw = address.text.toString().trim()
            if (raw.isBlank()) return@setOnClickListener
            val url = if (raw.startsWith("http://") || raw.startsWith("https://")) raw else "http://$raw"
            prefs.edit().putString(KEY_ADDR, url).apply()
            web.visibility = View.VISIBLE
            web.loadUrl(url)
        }
    }

    override fun onPause() {
        super.onPause()
        CookieManager.getInstance().flush()
    }

    override fun onBackPressed() {
        val web = findViewById<WebView>(R.id.remoteWeb)
        if (web.canGoBack()) web.goBack() else super.onBackPressed()
    }

    companion object {
        private const val PREFS = "remote_config"
        private const val KEY_ADDR = "address"
        const val EXTRA_URL = "url"
    }
}
