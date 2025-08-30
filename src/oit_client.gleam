import device.{type Device}
import gleam/erlang/process.{type Subject}
import gleam/otp/actor
import measurement
import sensor

pub fn main() {
  let assert Ok(actor) =
    actor.new(0) |> actor.on_message(handle_message) |> actor.start

  let devices = actor.call(actor.data, waiting: 10, sending: GetDevices)
  let sensors = actor.call(actor.data, waiting: 10, sending: GetSensors)
  let measurements =
    actor.call(actor.data, waiting: 10, sending: GetMeasurements)
}

pub fn handle_message(state: Int, message: Message) -> actor.Next(Int, Message) {
  case message {
    GetDevices(resp) -> {
      let assert Ok(devices) =
        device.get_devices("http://hemrs.frikk.io/api/devices")
      actor.send(resp, devices)
      actor.continue(state)
    }
    GetMeasurements(resp) -> {
      let assert Ok(measurements) =
        measurement.get_measurements("http://hemrs.frikk.io/api/measurements")
      actor.send(resp, measurements)
      actor.continue(state)
    }
    GetSensors(resp) -> {
      let assert Ok(sensors) =
        sensor.get_sensors("http://hemrs.frikk.io/api/sensors")
      actor.send(resp, sensors)
      actor.continue(state)
    }
  }
}

pub type Message {
  GetDevices(resp: Subject(List(Device)))
  GetSensors(resp: Subject(List(sensor.Sensor)))
  GetMeasurements(resp: Subject(List(measurement.Measurement)))
}
