use directories::ProjectDirs;
use std::ffi::OsString;
use std::os::unix::process::CommandExt;
use std::process::{Command, Stdio};
use std::{env, fs, io};

fn browser_bin() -> Result<OsString, String> {
    env::var_os("CHROMIUM_BIN")
        .filter(|val| !val.is_empty())
        .ok_or_else(|| {
            "CHROMIUM_BIN is not set or is empty. Expected the path to ungoogled-chromium."
                .to_string()
        })
}

fn main() -> io::Result<()> {
    let chromium = browser_bin().map_err(|msg| io::Error::new(io::ErrorKind::InvalidInput, msg))?;

    let project_dir = ProjectDirs::from("opik", "opik", "whatsapp").ok_or_else(|| {
        io::Error::new(
            io::ErrorKind::NotFound,
            "Could not determine home/project directories",
        )
    })?;

    let profile_path = project_dir.config_dir();
    fs::create_dir_all(profile_path)?;

    let mut user_data = OsString::from("--user-data-dir=");
    user_data.push(profile_path.as_os_str());

    let err = Command::new(&chromium)
        .arg(user_data)
        .env_remove("DBUS_SESSION_BUS_ADDRESS")
        .arg("--class=whatspp")
        .arg("--name=whatsapp")
        .arg("--window-name=whatsapp")
        .arg("--new-window")
        .arg("--bwsi")
        .arg("--no-default-browser-check")
        .arg("--ozone-platform=x11")
        .arg("--gtk-version=4")
        .arg("--disable-gtk-ime")
        .arg("--app=https://web.whatsapp.com")
        .stdout(Stdio::null())
        .stderr(Stdio::null())
        .exec();

    Err(err)
}
