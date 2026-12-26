# SafeSpace - public safety and Incident reporting Platform 🛡️

A comprehensive web-based safety platform designed to empower women and public communities through incident reporting, real-time alerts, community support, and emergency response features.

## 🌟 Overview

SafeSpace is a full-stack web application that provides a secure environment for reporting safety incidents, tracking safety zones, accessing emergency services, and building community support networks. The platform combines modern web technologies with real-time communication to create a responsive and reliable safety ecosystem.

## 🎬 Demo Video

[![SafeSpace Demo](https://img.youtube.com/vi/4q2guKDmXN0/maxresdefault.jpg)](https://youtu.be/4q2guKDmXN0)

▶️ **[Watch the full demo on YouTube](https://youtu.be/4q2guKDmXN0)**

---

## Features

| Area | What it does |
|---|---|
| **SOS** | Sends your location to your emergency contacts by SMS, call and email, and shows it to users within 5 km who turned that on. The page tells you who was really reached. For the others it offers a ready SMS from your own phone. |
| **Walk With Me** | Shares your live position through a private link. If you do not arrive in time, your contacts are alerted, also when your phone is off. |
| **Fake call** | Lets your phone ring as if someone calls, to get out of a situation. |
| **Reports** | Private, public or anonymous, with photos and files. Every file gets a SHA-256 hash, so you can prove later that it was not changed. |
| **Map** | Safe places, areas with incidents and a heat map. It never shows the exact place of a report. |
| **Community** | Neighborhood groups, alerts, and help from people nearby. |
| **Support** | Legal aid, medical support, courses, emergency services. |
| **Account** | Devices you are logged in on, download of all your data, pausing or deleting the account. |
| **Admin** | Reports, alerts, approvals and disputes, with real numbers only. |

The app does not contact the police. Its pages offer 999 and 109 to call.

## Run it

You need PHP 8.1 or newer (`mysqli`, `curl`, `fileinfo`), MySQL 8 or MariaDB 10.6 or newer, and Composer.

```bash
composer install
cp .env.example .env                # database and the rest
mysql -e "CREATE DATABASE space_login"
mysql space_login < database/schema.sql
php scripts/create-admin.php        # your administrator account
php -S localhost:8000 router.php
```

With Apache, `.htaccess` has to be active (`AllowOverride All`, `mod_rewrite`): it keeps uploads and internal files private.
On nginx, write the same rules by hand.

**Cron**, for walks that end too late:

```cron
* * * * * php /path/to/scripts/check-overdue-walks.php
```

**SMS, calls and email** need the Twilio and SMTP settings in `.env`. Without them the app says that nobody was reached.

### Updating an older installation

1. Make a backup of the database and of `uploads/`.
2. Run `composer install` and `php scripts/migrate.php`. It adds what is missing and can run twice.
3. The Node.js and WebSocket servers are gone. Stop them.
4. Everybody has to log in again.

## Tests

The tests create and delete users. Use an empty database.

```bash
TEST_DATABASE=yes BASE_URL=http://localhost:8000 php tests/run.php
```

They open every page as a visitor, a user and an administrator, and check who may see what, uploads, SOS, walks, the map, sessions and login tokens.

## Structure

| Path | Content |
|---|---|
| `*.php` | The pages |
| `api/` | JSON for the pages: `map.php`, `walk_control.php`, `walk_track.php`, alerts |
| `includes/` | `bootstrap.php` (first line of every page), login, uploads, walks, notifications, database |
| `database/schema.sql` | Tables, triggers and reference data, without any user |
| `scripts/` | `migrate.php`, `create-admin.php`, `check-overdue-walks.php` |
| `file.php` | The only way to an uploaded file. It checks who is asking. |

`ARCHITECTURE.md` and `FEATURES.md` describe the first version in detail.
