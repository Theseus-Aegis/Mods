//! Apollo Server: the game server's side of Chronos persistence (players, vehicles, lockers),
//! talking to Minotaur's Apollo API. The commands keep Apollo's names and replies.
//!
//! Settings, from the environment (the server runs in Docker): `APOLLO_SERVER_TOKEN` (from the
//! website's admin, Chronos · Apollo › Game servers), `APOLLO_SERVER_LIVE=true` on the live server
//! (every other server uses the development website), and `APOLLO_LIVE_URL` / `APOLLO_DEV_URL`
//! only if the live / development website isn't the usual one; see backend::Config.
//!
//! Without a token every command but `version` and `getApi` is refused ("error") and nothing is
//! sent: a mission run in Eden, single player or hosted by a player isn't a game server
//! Minotaur knows.

use std::fs::{create_dir_all, File};
use std::path::Path;
use std::sync::OnceLock;

use arma_rs::{arma, Extension};
use log::{error, info, LevelFilter};
use simplelog::{Config as LogConfig, WriteLogger};

pub mod backend;
pub mod handler;

use backend::{Config, Http};
use handler::Handler;

const LOG_PATH: &str = "./logs/tac_apollo_server.log";

static HANDLER: OnceLock<Handler<Http>> = OnceLock::new();
static LIVE: OnceLock<bool> = OnceLock::new();
static TOKEN_SET: OnceLock<bool> = OnceLock::new();

fn handler() -> &'static Handler<Http> {
    HANDLER.get_or_init(|| {
        let config = Config::load();
        if config.token.is_empty() {
            error!("No token set (APOLLO_SERVER_TOKEN): every command is refused, nothing is sent to {}", config.url);
        } else {
            info!("Minotaur Apollo API at {}", config.url);
        }
        let _ = LIVE.set(config.live);
        let _ = TOKEN_SET.set(!config.token.is_empty());
        Handler::new(Http::new(config))
    })
}

#[arma]
pub fn init() -> Extension {
    let log_path = Path::new(LOG_PATH);
    if create_dir_all(log_path.parent().unwrap()).is_ok()
        && let Ok(file) = File::create(log_path)
    {
        let _ = WriteLogger::init(LevelFilter::Info, LogConfig::default(), file);
    }
    Extension::build()
        .version(env!("CARGO_PKG_VERSION").to_string())
        .command("version", version)
        .command("getApi", get_api)
        .command("resetServer", reset_server)
        .command("serverInfo", server_info)
        .command("storeInfantry", store_infantry)
        .command("infantryLoaded", infantry_loaded)
        .command("playerDied", player_died)
        .command("lockerAction", locker_action)
        .command("lockerTakeKit", locker_take_kit)
        .command("bodybagReturn", bodybag_return)
        .command("retrieveLockerQueue", retrieve_locker_queue)
        .command("generateUniqueID", generate_unique_id)
        .command("retrieveAllVehicles", retrieve_all_vehicles)
        .command("getVehicleList", get_vehicle_list)
        .command("isVehiclesAllLoaded", is_vehicles_all_loaded)
        .command("getVehicle", get_vehicle)
        .command("storeVehicle", store_vehicle)
        .command("removeVehicle", remove_vehicle)
        .finish()
}

pub fn version() -> &'static str {
    env!("CARGO_PKG_VERSION")
}

/// The handler, only when a token is set (see the top).
fn minotaur() -> Option<&'static Handler<Http>> {
    let handler = handler();
    TOKEN_SET.get().copied().unwrap_or(false).then_some(handler)
}

fn refused() -> String {
    "error".into()
}

/// "live" or "dev": the website this server uses, which players' apollo-client then uses too.
fn get_api() -> &'static str {
    handler();
    if LIVE.get().copied().unwrap_or(false) { "live" } else { "dev" }
}

fn reset_server(players: String, vehicles: String, server: String, map: String, mission: String) -> String {
    minotaur().map_or_else(refused, |h| h.reset_server(players, vehicles, server, map, mission))
}

fn server_info(server: String, map: String, mission: String, resets: String, players: String, vehicles: String) -> String {
    minotaur().map_or_else(refused, |h| h.server_info(server, map, mission, resets, players, vehicles))
}

#[allow(clippy::too_many_arguments)]
fn store_infantry(
    kind: String, id: String, name: String, position: String, direction: String, loadout: String, weapon: String,
    variables: String,
) -> String {
    minotaur().map_or_else(refused, |h| h.store_infantry(kind, id, name, position, direction, loadout, weapon, variables))
}

fn infantry_loaded(id: String) -> String {
    minotaur().map_or_else(refused, |h| h.infantry_loaded(id))
}

fn player_died(id: String, death_key: String, loadout: String, variables: String) -> String {
    minotaur().map_or_else(refused, |h| h.player_died(id, death_key, loadout, variables))
}

fn bodybag_return(id: String, death_key: String, contents: String) -> String {
    minotaur().map_or_else(refused, |h| h.bodybag_return(id, death_key, contents))
}

fn locker_action(
    action: String, id: String, item: String, box_class: String, quantity: String, keep_magazines: String,
    partial: String,
) -> String {
    minotaur().map_or_else(refused, |h| h.locker_action(action, id, item, box_class, quantity, keep_magazines, partial))
}

fn locker_take_kit(kit: String, id: String) -> String {
    minotaur().map_or_else(refused, |h| h.locker_take_kit(kit, id))
}

fn retrieve_locker_queue(id: String) -> String {
    minotaur().map_or_else(refused, |h| h.retrieve_locker_queue(id))
}

fn generate_unique_id() -> String {
    minotaur().map_or_else(refused, |_| handler::generate_unique_id())
}

fn retrieve_all_vehicles() -> String {
    minotaur().map_or_else(refused, |h| h.retrieve_all_vehicles())
}

fn get_vehicle_list() -> String {
    minotaur().map_or_else(refused, |h| h.get_vehicle_list())
}

fn is_vehicles_all_loaded() -> String {
    minotaur().map_or_else(refused, |h| h.is_vehicles_all_loaded())
}

fn get_vehicle(id: String) -> String {
    minotaur().map_or_else(refused, |h| h.get_vehicle(id))
}

fn store_vehicle(id: String, data: String) -> String {
    minotaur().map_or_else(refused, |h| h.store_vehicle(id, data))
}

fn remove_vehicle(id: String) -> String {
    minotaur().map_or_else(refused, |h| h.remove_vehicle(id))
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn commands_take_arma_arguments() {
        let extension = init().testing();
        let (version, _) = extension.call("version", None);
        assert_eq!(version, env!("CARGO_PKG_VERSION"));
        let (api, _) = extension.call("getApi", None);
        assert_eq!(api, if std::env::var("APOLLO_SERVER_LIVE").is_ok_and(|v| v == "true") { "live" } else { "dev" });
        let token_set = std::env::var("APOLLO_SERVER_TOKEN").is_ok_and(|v| !v.trim().is_empty());
        let (id, code) = extension.call("generateUniqueID", None);
        assert_eq!((id.len(), code), (if token_set { 13 } else { 5 }, 0)); // "error" without a token
        // Unknown player: no request is made, so this works without Minotaur; without a token
        // it's refused before that.
        let args = ["\"save\"", "\"765\"", "\"Jon\"", "\"[1,2,3]\"", "\"90\"", "\"[]\"", "\"\"", "\"[]\""];
        let (reply, code) = extension.call("storeInfantry", Some(args.iter().map(|a| a.to_string()).collect()));
        assert_eq!((reply.as_str(), code), (if token_set { "terminated" } else { "error" }, 0));
        let (reply, _) = extension.call("retrieveLockerQueue", Some(vec!["\"765\"".into()]));
        assert_eq!(reply, "error");
        if !token_set {
            let args = ["\"true\"", "\"true\"", "\"Server\"", "\"VR\"", "\"test\""];
            let (reply, _) = extension.call("resetServer", Some(args.iter().map(|a| a.to_string()).collect()));
            assert_eq!(reply, "error");
            let args = ["\"Server\"", "\"VR\"", "\"test\"", "\"false\"", "\"true\"", "\"true\""];
            let (reply, _) = extension.call("serverInfo", Some(args.iter().map(|a| a.to_string()).collect()));
            assert_eq!(reply, "error");
        }
    }
}
