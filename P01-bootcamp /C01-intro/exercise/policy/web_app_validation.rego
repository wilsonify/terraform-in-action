package web_app.validation

default allow = false

# Allow only if no violations exist
allow {
    count(violations) == 0
}

# Collect all violations for non-approved instance types
violations[{
    "module": module_label,
    "reason": sprintf("Invalid instance type: %s", [instance_type])
}] {
    some module_label, i
    module := input.module[module_label][i]
    module.source == "./modules/web_app"
    instance_type := module.variables.web_instance_type
    not approved_instance_type(instance_type)
}

# Collect all violations for non-Ubuntu AMIs
violations[{
    "module": module_label,
    "reason": sprintf("Invalid AMI ID (non-Ubuntu): %s", [ami_id])
}] {
    some module_label, i
    module := input.module[module_label][i]
    module.source == "./modules/web_app"
    ami_id := module.variables.web_image_id
    not ubuntu_ami(ami_id)
}

# --- Approved types and AMIs ---

approved_instance_types := {
    "t2.micro",
    "t2.small",
    "t3.micro",
    "t3.small",
}

approved_instance_type(t) {
    approved_instance_types[t]
}

ubuntu_ami_ids := {
    "ami-0c02fb55956c7d316",
    # Add others here as needed
}

ubuntu_ami(id) {
    ubuntu_ami_ids[id]
}
