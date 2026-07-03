class_name TransportJob
extends RefCounted
## One transport order: move cargo from a pickup entity to a dropoff
## entity. Entities are buildings or fields, referenced by kind + id.

const STATUS_PENDING := &"pending"
const STATUS_ACTIVE := &"active"
const STATUS_BLOCKED := &"blocked"
const STATUS_COMPLETED := &"completed"
const STATUS_CANCELLED := &"cancelled"

const ENTITY_BUILDING := &"building"
const ENTITY_FIELD := &"field"

var id: int = -1
var cargo_id: StringName
var amount: int = 0
var pickup_kind: StringName = ENTITY_BUILDING
var pickup_id: int = -1
var dropoff_kind: StringName = ENTITY_BUILDING
var dropoff_id: int = -1
var status: StringName = STATUS_PENDING
var assigned_vehicle_id: int = -1
## Debug note explaining the last block/cancel reason.
var note: String = ""


func describe() -> String:
	var text := "Job #%d %s x%d %s" % [id, cargo_id, amount, status]
	if not note.is_empty():
		text += " (%s)" % note
	return text
