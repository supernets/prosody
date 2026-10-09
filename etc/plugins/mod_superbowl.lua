-- Bookmark superbowl@muc.supernets.org (autojoin) for new accounts, once at signup.
-- Users can remove it like any other bookmark; it is never re-added.

local st      = require "util.stanza";
local mod_pep = module:depends "pep";

local room    = "superbowl@muc.supernets.org";
local options = { persist_items = true; max_items = "max"; send_last_published_item = "never"; access_model = "whitelist" };

function add(username) -- Also called from the admin shell for existing accounts
	local item = st.stanza("item", { xmlns = "http://jabber.org/protocol/pubsub"; id = room })
		:tag("conference", { xmlns = "urn:xmpp:bookmarks:1"; name = "superbowl"; autojoin = "true" });
	return mod_pep.get_pep_service(username):publish("urn:xmpp:bookmarks:1", true, room, item, options);
end

module:hook("user-registered", function (event)
	local ok, err = add(event.username);
	if not ok then
		module:log("error", "Could not bookmark %s for %s: %s", room, event.username, err);
	end
end);
