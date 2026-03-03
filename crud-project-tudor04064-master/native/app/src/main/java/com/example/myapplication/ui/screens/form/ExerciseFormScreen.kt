package com.example.myapplication.ui.screens.form

import androidx.compose.foundation.layout.*
import androidx.compose.material3.*
import androidx.compose.runtime.*
import androidx.compose.ui.Modifier
import androidx.compose.ui.unit.dp
import com.example.myapplication.data.Exercise

@OptIn(ExperimentalMaterial3Api::class)
@Composable
fun ExerciseFormScreen(
    title: String,
    initial: Exercise?,
    onSave: (Exercise) -> Unit,
    onCancel: () -> Unit
) {
    var name by remember { mutableStateOf(initial?.name ?: "") }
    var group by remember { mutableStateOf(initial?.muscleGroup ?: "") }
    var equipment by remember { mutableStateOf(initial?.equipment ?: "") }
    var reps by remember { mutableStateOf((initial?.reps ?: 0).toString()) }
    var weight by remember { mutableStateOf((initial?.weight ?: 0.0).toString()) }
    var notes by remember { mutableStateOf(initial?.notes ?: "") }

    var errors by remember { mutableStateOf(mapOf<String, String>()) }

    fun validate(): Boolean {
        val e = mutableMapOf<String, String>()
        if (name.isBlank()) e["name"] = "Name required"
        if (group.isBlank()) e["group"] = "Muscle group required"
        val r = reps.toIntOrNull()
        if (r == null || r <= 0) e["reps"] = "Reps must be > 0"
        val w = weight.toDoubleOrNull()
        if (w == null || w < 0) e["weight"] = "Weight must be ≥ 0"
        errors = e
        return e.isEmpty()
    }

    Scaffold(topBar = { TopAppBar(title = { Text(title) }) }) { padding ->
        Column(
            Modifier
                .fillMaxSize()
                .padding(padding)
                .padding(16.dp),
            verticalArrangement = Arrangement.spacedBy(12.dp)
        ) {
            OutlinedTextField(
                value = name, onValueChange = { name = it },
                label = { Text("Name") }, isError = "name" in errors,
                supportingText = { Text(errors["name"] ?: "") }
            )
            OutlinedTextField(
                value = group, onValueChange = { group = it },
                label = { Text("Muscle group") }, isError = "group" in errors,
                supportingText = { Text(errors["group"] ?: "") }
            )
            OutlinedTextField(value = equipment, onValueChange = { equipment = it }, label = { Text("Equipment") })
            OutlinedTextField(
                value = reps, onValueChange = { reps = it },
                label = { Text("Reps") }, isError = "reps" in errors,
                supportingText = { Text(errors["reps"] ?: "") }
            )
            OutlinedTextField(
                value = weight, onValueChange = { weight = it },
                label = { Text("Weight") }, isError = "weight" in errors,
                supportingText = { Text(errors["weight"] ?: "") }
            )
            OutlinedTextField(value = notes, onValueChange = { notes = it }, label = { Text("Notes") })

            Row(horizontalArrangement = Arrangement.spacedBy(12.dp)) {
                Button(onClick = {
                    if (validate()) {
                        val model = Exercise(
                            id = initial?.id ?: 0,
                            name = name.trim(),
                            muscleGroup = group.trim(),
                            equipment = equipment.trim(),
                            reps = reps.toInt(),
                            weight = weight.toDouble(),
                            notes = notes.trim()
                        )
                        onSave(model)
                    }
                }) { Text("Save") }

                OutlinedButton(onClick = onCancel) { Text("Cancel") }
            }
        }
    }
}
