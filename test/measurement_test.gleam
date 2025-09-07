import birl
import gleeunit/should
import measurement.{
  Measurement, average_measurement, celsius_to_kelvin,
  find_measurements_by_device_name, find_measurements_close_in_time,
  find_measurements_close_to_measurement, kelvin_ratio, measurement_from_json,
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

pub fn find_measurements_close_in_time_test() {
  let assert Ok(reference_time) = birl.parse("2023-01-01T12:00:00Z")
  let assert Ok(timestamp1) = birl.parse("2023-01-01T11:59:30Z")
  // 30 seconds before
  let assert Ok(timestamp2) = birl.parse("2023-01-01T12:00:30Z")
  // 30 seconds after
  let assert Ok(timestamp3) = birl.parse("2023-01-01T12:02:00Z")
  // 2 minutes after (outside 60s threshold)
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
      24.0,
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
      "Room A",
      "Temperature",
    ),
  ]
  find_measurements_close_in_time(measurements, reference_time, 60)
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
      timestamp2,
      24.0,
      "Celsius",
      "Temp Sensor",
      "Room A",
      "Temperature",
    ),
  ])
}

pub fn find_measurements_close_in_time_no_matches_test() {
  let assert Ok(reference_time) = birl.parse("2023-01-01T12:00:00Z")
  let assert Ok(timestamp) = birl.parse("2023-01-01T13:00:00Z")
  // 1 hour after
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
  find_measurements_close_in_time(measurements, reference_time, 60)
  |> should.equal([])
}

pub fn find_measurements_close_in_time_empty_list_test() {
  let assert Ok(reference_time) = birl.parse("2023-01-01T12:00:00Z")
  find_measurements_close_in_time([], reference_time, 60)
  |> should.equal([])
}

pub fn find_measurements_close_in_time_exact_threshold_test() {
  let assert Ok(reference_time) = birl.parse("2023-01-01T12:00:00Z")
  let assert Ok(timestamp) = birl.parse("2023-01-01T12:01:00Z")
  // exactly 60 seconds after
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
  find_measurements_close_in_time(measurements, reference_time, 60)
  |> should.equal([
    Measurement(
      timestamp,
      23.5,
      "Celsius",
      "Temp Sensor",
      "Room A",
      "Temperature",
    ),
  ])
}

pub fn find_measurements_close_to_measurement_test() {
  let assert Ok(reference_time) = birl.parse("2023-01-01T12:00:00Z")
  let assert Ok(timestamp1) = birl.parse("2023-01-01T11:59:30Z")
  // 30 seconds before
  let assert Ok(timestamp2) = birl.parse("2023-01-01T12:00:30Z")
  // 30 seconds after
  let assert Ok(timestamp3) = birl.parse("2023-01-01T12:02:00Z")
  // 2 minutes after (outside 60s threshold)

  let reference_measurement =
    Measurement(
      reference_time,
      22.0,
      "Celsius",
      "Reference Sensor",
      "Room A",
      "Temperature",
    )

  let other_measurements = [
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
      24.0,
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
      "Room A",
      "Temperature",
    ),
  ]

  find_measurements_close_to_measurement(
    reference_measurement,
    other_measurements,
    60,
  )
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
      timestamp2,
      24.0,
      "Celsius",
      "Temp Sensor",
      "Room A",
      "Temperature",
    ),
  ])
}

pub fn find_measurements_close_to_measurement_no_matches_test() {
  let assert Ok(reference_time) = birl.parse("2023-01-01T12:00:00Z")
  let assert Ok(timestamp) = birl.parse("2023-01-01T13:00:00Z")
  // 1 hour after

  let reference_measurement =
    Measurement(
      reference_time,
      22.0,
      "Celsius",
      "Reference Sensor",
      "Room A",
      "Temperature",
    )

  let other_measurements = [
    Measurement(
      timestamp,
      23.5,
      "Celsius",
      "Temp Sensor",
      "Room A",
      "Temperature",
    ),
  ]

  find_measurements_close_to_measurement(
    reference_measurement,
    other_measurements,
    60,
  )
  |> should.equal([])
}

pub fn find_measurements_close_to_measurement_empty_list_test() {
  let assert Ok(reference_time) = birl.parse("2023-01-01T12:00:00Z")

  let reference_measurement =
    Measurement(
      reference_time,
      22.0,
      "Celsius",
      "Reference Sensor",
      "Room A",
      "Temperature",
    )

  find_measurements_close_to_measurement(reference_measurement, [], 60)
  |> should.equal([])
}

pub fn celsius_to_kelvin_test() {
  celsius_to_kelvin(0.0) |> should.equal(273.15)
}

pub fn celsius_to_kelvin_positive_test() {
  celsius_to_kelvin(25.0) |> should.equal(298.15)
}

pub fn celsius_to_kelvin_negative_test() {
  celsius_to_kelvin(-10.0) |> should.equal(263.15)
}

pub fn celsius_to_kelvin_decimal_test() {
  celsius_to_kelvin(20.5) |> should.equal(293.65)
}

pub fn kelvin_ratio_test() {
  let assert Ok(timestamp) = birl.parse("2023-01-01T12:00:00Z")

  let measurement1 =
    Measurement(
      timestamp,
      25.0,
      "Celsius",
      "Temp Sensor",
      "Room A",
      "Temperature",
    )

  let measurement2 =
    Measurement(
      timestamp,
      0.0,
      "Celsius",
      "Temp Sensor",
      "Room A",
      "Temperature",
    )

  kelvin_ratio(measurement1, measurement2)
  |> should.equal(Ok(298.15 /. 273.15))
}

pub fn kelvin_ratio_equal_temperatures_test() {
  let assert Ok(timestamp) = birl.parse("2023-01-01T12:00:00Z")

  let measurement1 =
    Measurement(
      timestamp,
      20.0,
      "Celsius",
      "Temp Sensor",
      "Room A",
      "Temperature",
    )

  let measurement2 =
    Measurement(
      timestamp,
      20.0,
      "Celsius",
      "Temp Sensor",
      "Room A",
      "Temperature",
    )

  kelvin_ratio(measurement1, measurement2)
  |> should.equal(Ok(1.0))
}

pub fn kelvin_ratio_negative_temperatures_test() {
  let assert Ok(timestamp) = birl.parse("2023-01-01T12:00:00Z")

  let measurement1 =
    Measurement(
      timestamp,
      -10.0,
      "Celsius",
      "Temp Sensor",
      "Room A",
      "Temperature",
    )

  let measurement2 =
    Measurement(
      timestamp,
      -5.0,
      "Celsius",
      "Temp Sensor",
      "Room A",
      "Temperature",
    )

  kelvin_ratio(measurement1, measurement2)
  |> should.equal(Ok(263.15 /. 268.15))
}

pub fn kelvin_ratio_division_by_zero_test() {
  let assert Ok(timestamp) = birl.parse("2023-01-01T12:00:00Z")

  let measurement1 =
    Measurement(
      timestamp,
      25.0,
      "Celsius",
      "Temp Sensor",
      "Room A",
      "Temperature",
    )

  let measurement2 =
    Measurement(
      timestamp,
      -273.15,
      "Celsius",
      "Temp Sensor",
      "Room A",
      "Temperature",
    )

  kelvin_ratio(measurement1, measurement2)
  |> should.equal(Error("Cannot divide by zero Kelvin"))
}

pub fn average_measurement_test() {
  let assert Ok(timestamp1) = birl.parse("2023-01-01T12:00:00Z")
  let assert Ok(timestamp2) = birl.parse("2023-01-01T13:00:00Z")
  let assert Ok(timestamp3) = birl.parse("2023-01-01T14:00:00Z")

  let measurements = [
    Measurement(
      timestamp1,
      20.0,
      "Celsius",
      "Temp Sensor",
      "Room A",
      "Temperature",
    ),
    Measurement(
      timestamp2,
      25.0,
      "Celsius",
      "Temp Sensor",
      "Room A",
      "Temperature",
    ),
    Measurement(
      timestamp3,
      30.0,
      "Celsius",
      "Temp Sensor",
      "Room A",
      "Temperature",
    ),
  ]

  average_measurement(measurements) |> should.equal(Ok(25.0))
}

pub fn average_measurement_single_measurement_test() {
  let assert Ok(timestamp) = birl.parse("2023-01-01T12:00:00Z")

  let measurements = [
    Measurement(
      timestamp,
      42.5,
      "Celsius",
      "Temp Sensor",
      "Room A",
      "Temperature",
    ),
  ]

  average_measurement(measurements) |> should.equal(Ok(42.5))
}

pub fn average_measurement_empty_list_test() {
  average_measurement([]) |> should.equal(Error("Cannot calculate average of empty list"))
}
