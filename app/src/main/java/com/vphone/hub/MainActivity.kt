package com.vphone.hub

import android.content.Intent
import android.net.Uri
import android.os.Bundle
import android.view.View
import androidx.appcompat.app.AppCompatActivity
import com.vphone.hub.accounts.AccountsActivity
import com.vphone.hub.automations.AutomationsActivity
import com.vphone.hub.mail.MailActivity

class MainActivity : AppCompatActivity() {

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        setContentView(R.layout.activity_main)

        findViewById<View>(R.id.cardCloud).setOnClickListener {
            startActivity(
                Intent(this, RemoteActivity::class.java)
                    .putExtra(RemoteActivity.EXTRA_URL, "https://github.com/codespaces")
            )
        }
        findViewById<View>(R.id.cardRemote).setOnClickListener {
            startActivity(Intent(this, RemoteActivity::class.java))
        }
        findViewById<View>(R.id.cardContainer).setOnClickListener {
            startActivity(
                Intent(
                    Intent.ACTION_VIEW,
                    Uri.parse("https://github.com/palcikia-crypto/vphone-hub/releases/tag/vphone-container-1.0.12")
                )
            )
        }
        findViewById<View>(R.id.cardAccounts).setOnClickListener {
            startActivity(Intent(this, AccountsActivity::class.java))
        }
        findViewById<View>(R.id.cardMail).setOnClickListener {
            startActivity(Intent(this, MailActivity::class.java))
        }
        findViewById<View>(R.id.cardAutomations).setOnClickListener {
            startActivity(Intent(this, AutomationsActivity::class.java))
        }
    }
}
