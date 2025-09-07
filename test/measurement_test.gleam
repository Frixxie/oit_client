import birl
import gleeunit/should
import measurement.{
  Measurement, find_measurements_by_device_name, measurement_from_json,
  measurement_to_json, measurement_to_string, measurements_from_json,
  measurements_to_string,
}

pub fn measurement_to_string_test() {
  let assert Ok(timestamp) = birl.parse("2023-01-01T12:00:00Z")
  let measurement =
    Measurement(
      timestamp,
      23.5,
      "Celsius",
      "Temp Sensor",
      "Room A",
      "Temperature",
    )
  let result = measurement_to_string(measurement)
  result
  |> should.equal(
    "Measurement { timestamp: 2023-01-01T12:00:00.000Z, value: 23.5, unit: Celsius, device_name: Temp Sensor, device_location: Room A, sensor_name: Temperature }",
  )
}

pub fn measurements_to_string_test() {
  let assert Ok(timestamp1) = birl.parse("2023-01-01T12:00:00Z")
  let assert Ok(timestamp2) = birl.parse("2023-01-01T13:00:00Z")
  let measurements = [
    Measurement(
      timestamp1,
      23.5,
      "Celsius",
      "Temp Sensor",
      "Room A",
      "Temperature",
    ),
    Measurement(
      timestamp2,
      65.0,
      "Percent",
      "Humidity Sensor",
      "Room B",
      "Humidity",
    ),
  ]
  let result = measurements_to_string(measurements)
  result
  |> should.equal(
    "Measurement { timestamp: 2023-01-01T12:00:00.000Z, value: 23.5, unit: Celsius, device_name: Temp Sensor, device_location: Room A, sensor_name: Temperature }\nMeasurement { timestamp: 2023-01-01T13:00:00.000Z, value: 65.0, unit: Percent, device_name: Humidity Sensor, device_location: Room B, sensor_name: Humidity }",
  )
}

pub fn measurement_from_json_test() {
  let json =
    "{\"timestamp\": \"2023-01-01T12:00:00Z\", \"value\": 23.5, \"unit\": \"Celsius\", \"device_name\": \"Temp Sensor\", \"device_location\": \"Room A\", \"sensor_name\": \"Temperature\"}"
  let assert Ok(measurement) = measurement_from_json(json)
  let assert Ok(expected_timestamp) = birl.parse("2023-01-01T12:00:00Z")
  measurement.timestamp |> should.equal(expected_timestamp)
  measurement.value |> should.equal(23.5)
  measurement.unit |> should.equal("Celsius")
  measurement.device_name |> should.equal("Temp Sensor")
  measurement.device_location |> should.equal("Room A")
  measurement.sensor_name |> should.equal("Temperature")
}

pub fn measurement_from_json_invalid_value_test() {
  let json =
    "{\"timestamp\": \"2023-01-01T12:00:00Z\", \"value\": \"invalid\", \"unit\": \"Celsius\", \"device_name\": \"Temp Sensor\", \"device_location\": \"Room A\", \"sensor_name\": \"Temperature\"}"
  measurement_from_json(json) |> should.be_error()
}

pub fn measurement_to_json_test() {
  let assert Ok(timestamp) = birl.parse("2023-01-01T12:00:00Z")
  let measurement =
    Measurement(
      timestamp,
      23.5,
      "Celsius",
      "Temp Sensor",
      "Room A",
      "Temperature",
    )
  let result = measurement_to_json(measurement)
  result
  |> should.equal(
    "{\"timestamp\":\"2023-01-01T12:00:00.000Z\",\"value\":23.5,\"unit\":\"Celsius\",\"device_name\":\"Temp Sensor\",\"device_location\":\"Room A\",\"sensor_name\":\"Temperature\"}",
  )
}

pub fn measurements_from_json_test() {
  let json =
    "[{\"timestamp\": \"2023-01-01T12:00:00Z\", \"value\": 23.5, \"unit\": \"Celsius\", \"device_name\": \"Temp Sensor\", \"device_location\": \"Room A\", \"sensor_name\": \"Temperature\"}, {\"timestamp\": \"2023-01-01T13:00:00Z\", \"value\": 65.0, \"unit\": \"Percent\", \"device_name\": \"Humidity Sensor\", \"device_location\": \"Room B\", \"sensor_name\": \"Humidity\"}]"
  let assert Ok(measurements) = measurements_from_json(json)
  let assert Ok(expected_timestamp1) = birl.parse("2023-01-01T12:00:00Z")
  let assert Ok(expected_timestamp2) = birl.parse("2023-01-01T13:00:00Z")
  measurements
  |> should.equal([
    Measurement(
      expected_timestamp1,
      23.5,
      "Celsius",
      "Temp Sensor",
      "Room A",
      "Temperature",
    ),
    Measurement(
      expected_timestamp2,
      65.0,
      "Percent",
      "Humidity Sensor",
      "Room B",
      "Humidity",
    ),
  ])
}

pub fn measurements_from_json_invalid_value_test() {
  let json =
    "[{\"timestamp\": \"2023-01-01T12:00:00Z\", \"value\": \"invalid\", \"unit\": \"Celsius\", \"device_name\": \"Temp Sensor\", \"device_location\": \"Room A\", \"sensor_name\": \"Temperature\"}]"
  measurements_from_json(json) |> should.be_error()
}

pub fn find_measurements_by_device_name_test() {
  let assert Ok(timestamp1) = birl.parse("2023-01-01T12:00:00Z")
  let assert Ok(timestamp2) = birl.parse("2023-01-01T13:00:00Z")
  let assert Ok(timestamp3) = birl.parse("2023-01-01T14:00:00Z")
  let measurements = [
    Measurement(
      timestamp1,
      23.5,
      "Celsius",
      "Temp Sensor",
      "Room A",
      "Temperature",
    ),
    Measurement(
      timestamp2,
      65.0,
      "Percent",
      "Humidity Sensor",
      "Room B",
      "Humidity",
    ),
    Measurement(
      timestamp3,
      25.0,
      "Celsius",
      "Temp Sensor",
      "Room C",
      "Temperature",
    ),
  ]
  find_measurements_by_device_name(measurements, "Temp Sensor")
  |> should.equal([
    Measurement(
      timestamp1,
      23.5,
      "Celsius",
      "Temp Sensor",
      "Room A",
      "Temperature",
    ),
    Measurement(
      timestamp3,
      25.0,
      "Celsius",
      "Temp Sensor",
      "Room C",
      "Temperature",
    ),
  ])
}

pub fn find_measurements_by_device_name_no_match_test() {
  let assert Ok(timestamp) = birl.parse("2023-01-01T12:00:00Z")
  let measurements = [
    Measurement(
      timestamp,
      23.5,
      "Celsius",
      "Temp Sensor",
      "Room A",
      "Temperature",
    ),
  ]
  find_measurements_by_device_name(measurements, "Nonexistent")
  |> should.equal([])
}

pub fn find_measurements_by_device_name_empty_list_test() {
  find_measurements_by_device_name([], "Temp Sensor")
  |> should.equal([])
}
