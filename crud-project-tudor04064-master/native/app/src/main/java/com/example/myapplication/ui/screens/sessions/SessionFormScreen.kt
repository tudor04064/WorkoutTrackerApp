package com.example.myapplication.ui.screens.sessions

import androidx.compose.foundation.layout.*
import androidx.compose.material3.*
import androidx.compose.runtime.*
import androidx.compose.ui.Modifier
import androidx.compose.ui.unit.dp
import com.example.myapplication.data.WorkoutSession

@OptIn(ExperimentalMaterial3Api::class)
@Composable
fun SessionFormScreen(
    title: String,
    initial: WorkoutSession?,          // null = Add; non-null = Edit (pre-filled)
    onSave: (WorkoutSession) -> Unit,
    onCancel: () -> Unit
) {
    var date by remember { mutableStateOf(initial?.date ?: "") }           // "YYYY-MM-DD"
    var stitle by remember { mutableStateOf(initial?.title ?: "") }
    var location by remember { mutableStateOf(initial?.location ?: "") }
    var rpe by remember { mutableStateOf((initial?.perceivedExertion ?: 7).toString()) }
    var notes by remember { mutableStateOf(initial?.notes ?: "") }
    var status by remember { mutableStateOf(initial?.status ?: "draft") }

    var errors by remember { mutableStateOf(mapOf<String, String>()) }

    fun validate(): Boolean {
        val e = mutableMapOf<String, String>()
        if (!date.matches(Regex("""\d{4}-\d{2}-\d{2}"""))) e["date"] = "Format YYYY-MM-DD"
        if (stitle.isBlank()) e["title"] = "Title required"
        val r = rpe.toIntOrNull()
        if (r == null || r !in 1..10) e["rpe"] = "RPE 1..10"
        if (status !in listOf("draft", "completed")) e["status"] = "draft or completed"
        errors = e
        return e.isEmpty()
    }

    Scaffold(topBar = { TopAppBar(title = { Text(title) }) }) { padding ->
        Column(
            Modifier.fillMaxSize().padding(padding).padding(16.dp),
            verticalArrangement = Arrangement.spacedBy(12.dp)
        ) {
            OutlinedTextField(value = date, onValueChange = { date = it }, label = { Text("Date (YYYY-MM-DD)") },
                isError = "date" in errors, supportingText = { Text(errors["date"] ?: "") })
            OutlinedTextField(value = stitle, onValueChange = { stitle = it }, label = { Text("Title") },
                isError = "title" in errors, supportingText = { Text(errors["title"] ?: "") })
            OutlinedTextField(value = location, onValueChange = { location = it }, label = { Text("Location") })
            OutlinedTextField(value = rpe, onValueChange = { rpe = it }, label = { Text("Perceived Exertion (1–10)") },
                isError = "rpe" in errors, supportingText = { Text(errors["rpe"] ?: "") })
            OutlinedTextField(value = status, onValueChange = { status = it }, label = { Text("Status (draft/completed)") },
                isError = "status" in errors, supportingText = { Text(errors["status"] ?: "") })
            OutlinedTextField(value = notes, onValueChange = { notes = it }, label = { Text("Notes") })

            Row(horizontalArrangement = Arrangement.spacedBy(12.dp)) {
                Button(onClick = {
                    if (validate()) {
                        onSave(
                            WorkoutSession(
                                id = initial?.id ?: 0,
                                date = date.trim(),
                                title = stitle.trim(),
                                location = location.trim(),
                                perceivedExertion = rpe.toInt(),
                                notes = notes.trim(),
                                status = status.trim()
                            )
                        )
                    }
                }) { Text("Save") }

                OutlinedButton(onClick = onCancel) { Text("Cancel") }
            }
        }
    }
}
