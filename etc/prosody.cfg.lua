-- SuperNETs XMPP (Prosody) — migrated to super-svc, runs in Docker with host networking.
-- Host networking means Prosody sees the REAL client IP, so mod_limits works per-user.

pidfile = "/run/prosody/prosody.pid";
data_path = "/var/lib/prosody"

log = {
	{ levels = { min = "info" }, to = "console" };
}

admins = { "acidvegas@xmpp.supernets.org" }

s2s_require_encryption = true

plugin_paths = { "/etc/prosody/plugins" }
modules_enabled = { "admin_shell"; "server_contact_info" } -- prosodyctl shell (local socket only), contact addresses (XEP-0157)

-- mod_register_limits (auto-loaded by registration in 13): 1 new account per IP per hour
registration_throttle_max    = 1
registration_throttle_period = 3600

-- TURN/STUN for voice/video calls (XEP-0215): the coturn service in docker-compose.yml. turn_external_* settings and the shared secret live in etc/turn.cfg.lua (not in git)
Include "turn.cfg.lua"

contact_info = {
	abuse   = { "mailto:admin@supernets.org" };
	admin   = { "mailto:admin@supernets.org" };
	support = { "https://supernets.org", "ircs://irc.supernets.org:6697/superbowl", "xmpp:superbowl@muc.supernets.org?join" };
}

limits = {
	c2s   = { rate = "10kb/s"; burst = "2s"; };
	s2sin = { rate = "10kb/s"; burst = "5s"; };
}

-- ===================================================================
-- Existing host: accounts unchanged (user@xmpp.supernets.org)
-- ===================================================================
VirtualHost "xmpp.supernets.org"
	modules_enabled = {
		"account_activity"; -- Last login/logout per account
		"admin_adhoc";
		"announce";
		"blocklist";
		"bookmarks";
		"carbons";
		"cloud_notify";
		"cloud_notify_extensions"; -- iOS (Monal) push: encrypted, lock screen previews, priority; only for clients that ask for it
		"csi_battery_saver"; -- Holds non-urgent traffic while a CSI-capable client is backgrounded
		--"dialback";
		"disco";
		"turn_external"; -- Hands clients STUN and short-lived TURN logins for coturn (settings in turn.cfg.lua)
		"limits";
		"mam";
		"offline";
		"pep";
		"ping";
		"private";
		"register";
		--"register_limits",
		"roster";
		"sasl2"; -- SASL2 + Bind2 + FAST + SM: one-round-trip logins and instant resume for clients that support it
		"sasl2_bind2";
		"sasl2_fast";
		"sasl2_sm";
		"saslauth";
		"smacks";
		"tls";
		"vcard_legacy"; -- Replaces mod_vcard, also serves avatars over PEP
		"user_account_management";
		"watchregistrations";
		"superbowl"; -- etc/plugins: bookmark superbowl for new accounts
	}

	allow_registration = true
	authentication = "internal_hashed"
	c2s_require_encryption = true

	disco_items = {
		{ "muc.supernets.org", "MUC Rooms" },
		{ "upload.xmpp.supernets.org", "XMPP File Uploads" }
	}

	ssl = {
		certificate = "/etc/prosody/certs/xmpp.supernets.org/fullchain.pem";
		key = "/etc/prosody/certs/xmpp.supernets.org/privkey.pem";
	}

-- ===================================================================
-- New host: separate accounts (user@supernets.org)
-- Shares the same MUC + upload components.
-- ===================================================================
VirtualHost "supernets.org"
	modules_enabled = {
		"account_activity"; -- Last login/logout per account
		"admin_adhoc";
		"announce";
		"blocklist";
		"bookmarks";
		"carbons";
		"cloud_notify";
		"cloud_notify_extensions"; -- iOS (Monal) push: encrypted, lock screen previews, priority; only for clients that ask for it
		"csi_battery_saver"; -- Holds non-urgent traffic while a CSI-capable client is backgrounded
		"disco";
		"turn_external"; -- Hands clients STUN and short-lived TURN logins for coturn (settings in turn.cfg.lua)
		"limits";
		"mam";
		"offline";
		"pep";
		"ping";
		"private";
		"register";
		"roster";
		"sasl2"; -- SASL2 + Bind2 + FAST + SM: one-round-trip logins and instant resume for clients that support it
		"sasl2_bind2";
		"sasl2_fast";
		"sasl2_sm";
		"saslauth";
		"smacks";
		"tls";
		"vcard_legacy"; -- Replaces mod_vcard, also serves avatars over PEP
		"user_account_management";
		"watchregistrations";
		"superbowl"; -- etc/plugins: bookmark superbowl for new accounts
	}

	allow_registration = true
	authentication = "internal_hashed"
	c2s_require_encryption = true

	disco_items = {
		{ "muc.supernets.org", "MUC Rooms" },
		{ "upload.xmpp.supernets.org", "XMPP File Uploads" }
	}

	ssl = {
		certificate = "/etc/prosody/certs/supernets.org/fullchain.pem";
		key = "/etc/prosody/certs/supernets.org/privkey.pem";
	}

Component "muc.supernets.org" "muc"
	name = "SuperNETs XMPP Chatrooms"
	muc_log_all_rooms = true -- Every room keeps scrollback (muc_mam, expires with the 1 week default)
	modules_enabled = {
		"s2s";
		"dialback";
		"disco";
		"muc";
		"muc_mam";
		"ping";
		"tls";
		"vcard";
	}

	ssl = {
		certificate = "/etc/prosody/certs/xmpp.supernets.org/fullchain.pem";
		key = "/etc/prosody/certs/xmpp.supernets.org/privkey.pem";
	}

Component "upload.xmpp.supernets.org" "http_file_share"
	modules_enabled = {
		"http_file_share";
		"dialback";
		"s2s";
		"tls";
	}
	http_external_url = "https://upload.xmpp.supernets.org:5281/"
	http_file_share_size_limit = 10*1024*1024
	http_file_share_daily_quota = 100*1024*1024
	http_file_share_global_quota = 1024*1024*1024
	http_file_share_expires_after = 7*24*60*60
	http_file_share_safe_file_types = {"image/*","video/*","audio/*","text/plain"}
	ssl = {
		certificate = "/etc/prosody/certs/xmpp.supernets.org/fullchain.pem";
		key = "/etc/prosody/certs/xmpp.supernets.org/privkey.pem";
	}
