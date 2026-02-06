output "step_function_arn" {
  value = "arn:aws:states:us-east-1:123456789012:stateMachine:placeholder"
}

output "glue_job_names" {
  value = ["preprocess-text", "deidentify-phi", "batch-sentiment"]
}
