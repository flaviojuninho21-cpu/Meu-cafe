@tool
extends EditorScript

func _run() -> void:
    var export := EditorExport.new()
    print("DIAG_EXPORT: ", export)
    var platform := EditorInterface.get_resource_filesystem()
    print("DIAG_FILESYSTEM: ", platform != null)
