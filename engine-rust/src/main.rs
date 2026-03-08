use warp::Filter;
use std::env;

#[tokio::main]
async fn main() {
    let port_key = "PORT";
    let default_port = 3000;
    let port = env::var(port_key)
        .unwrap_or_else(|_| default_port.to_string())
        .parse()
        .unwrap_or(default_port);

    let route = warp::any().map(|| "Rust Engine running");

    println!("Starting server on port {}", port);
    warp::serve(route).run(([0, 0, 0, 0], port)).await;
}
