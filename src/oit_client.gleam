import device.{type Device, devices_to_string}
import gleam/erlang/process.{type Subject}
import gleam/io
import gleam/list
import gleam/otp/actor
import measurement.{measurements_to_string}
import sensor.{sensors_to_string}

pub fn main() {
  let assert Ok(actor) =
    actor.new([]) |> actor.on_message(handle_message) |> actor.start

  actor.send(actor.data, GetDevices)
  actor.send(actor.data, GetSensors)
  actor.send(actor.data, GetMeasurements)

  let data = actor.call(actor.data, waiting: 100_000, sending: GetData)

  list.each(data, fn(d) {
    case d {
      Devices(devices) -> io.print(devices_to_string(devices))
      Sensors(sensors) -> io.print(sensors_to_string(sensors))
      Measurements(measurements) ->
        io.print(measurements_to_string(measurements))
    }
  })
}

pub fn handle_message(
  state: List(Data),
  message: Message,
) -> actor.Next(List(Data), Message) {
  case message {
    GetDevices -> {
      let assert Ok(devices) =
        device.get_devices("http://hemrs.frikk.io/api/devices")
      let state = list.append(state, [Devices(devices)])
      actor.continue(state)
    }
    GetMeasurements -> {
      let assert Ok(measurements) =
        measurement.get_measurements("http://hemrs.frikk.io/api/measurements")

      let state = list.append(state, [Measurements(measurements)])
      actor.continue(state)
    }
    GetSensors -> {
      let assert Ok(sensors) =
        sensor.get_sensors("http://hemrs.frikk.io/api/sensors")
      let state = list.append(state, [Sensors(sensors)])
      actor.continue(state)
    }
    GetData(resp) -> {
      actor.send(resp, state)
      actor.continue(state)
    }
  }
}

pub type Data {
  Devices(List(Device))
  Sensors(List(sensor.Sensor))
  Measurements(List(measurement.Measurement))
}

pub type Message {
  GetDevices
  GetSensors
  GetMeasurements
  GetData(resp: Subject(List(Data)))
}
