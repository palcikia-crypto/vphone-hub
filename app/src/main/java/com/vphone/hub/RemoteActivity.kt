package com.vphone.hub

import android.annotation.SuppressLint
import android.os.Bundle
import android.view.View
import android.webkit.CookieManager
import android.webkit.WebChromeClient
import android.webkit.WebView
import android.webkit.WebViewClient
import android.widget.EditText
import android.widget.ProgressBar
import androidx.appcompat.app.AppCompatActivity
import com.google.android.material.button.MaterialButton

class RemoteActivity : AppCompatActivity() {

    @SuppressLint("SetJavaScriptEnabled")
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        setContentView(R.layout.activity_remote)
        val address = findViewById<EditText>(R.id.remoteAddress)
        val inputBar = findViewById<View>(R.id.inputBar)
        val progress = findViewById<ProgressBar>(R.id.progress)
        val web = findViewById<WebView>(R.id.remoteWeb)
        val prefs = getSharedPreferences(PREFS, MODE_PRIVATE)

        web.settings.apply {
            javaScriptEnabled = true
            domStorageEnabled = true
            mediaPlaybackRequiresUserGesture = false
            useWideViewPort = true
            loadWithOverviewMode = true
        }
        web.webChromeClient = object : WebChromeClient() {
            override fun onProgressChanged(view: WebView?, newProgress: Int) {
                progress.visibility = if (newProgress < 100) View.VISIBLE else View.GONE
                progress.progress = newProgress
            }
        }
        web.webViewClient = WebViewClient()
        CookieManager.getInstance().setAcceptCookie(true)
        CookieManager.getInstance().setAcceptThirdPartyCookies(web, true)

        findViewById<MaterialButton>(R.id.btnConnect).setOnClickListener {
            val raw = address.text.toString().trim()
            if (raw.isBlank()) return@setOnClickListener
            val url = if (raw.startsWith("http://") || raw.startsWith("https://")) raw else "http://$raw"
            prefs.edit().putString(KEY_ADDR, url).apply()
            web.visibility = View.VISIBLE
            web.loadUrl(url)
        }

        val preset = intent?.getStringExtra(EXTRA_URL)
        if (!preset.isNullOrBlank()) {
            inputBar.visibility = View.GONE
            web.settings.userAgentString = DESKTOP_USER_AGENT
            web.visibility = View.VISIBLE
            web.loadUrl(preset)
        } else {
            val saved = prefs.getString(KEY_ADDR, "")
            if (!saved.isNullOrBlank()) {
                address.setText(saved)
                web.visibility = View.VISIBLE
                web.loadUrl(saved)
            }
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
        private const val DESKTOP_USER_AGENT =
            "Mozilla/5.0 (X11; Linux x86_64) AppleWebKit/537.36 (KHTML, like Gecko) " +
                "Chrome/124.0.0.0 Safari/537.36"
    }
}
