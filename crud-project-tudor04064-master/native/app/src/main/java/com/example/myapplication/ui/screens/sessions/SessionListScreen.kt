package com.example.myapplication.ui.screens.sessions

import androidx.compose.foundation.layout.*
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.lazy.items
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.Add
import androidx.compose.material.icons.filled.Delete
import androidx.compose.material.icons.filled.Edit
import androidx.compose.material3.*
import androidx.compose.runtime.*
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.unit.dp
import androidx.lifecycle.compose.collectAsStateWithLifecycle
import com.example.myapplication.data.WorkoutSession
import com.example.myapplication.ui.screens.components.ConfirmDeleteDialog
import com.example.myapplication.viewmodel.WorkoutSessionViewModel

@OptIn(ExperimentalMaterial3Api::class)
@Composable
fun SessionListScreen(
    vm: WorkoutSessionViewModel,
    onAdd: () -> Unit,
    onEdit: (Int) -> Unit
) {
    val state by vm.state.collectAsStateWithLifecycle()
    var idToDelete by remember { mutableStateOf<Int?>(null) }

    Scaffold(
        topBar = { TopAppBar(title = { Text("Sessions") }) },
        floatingActionButton = { FloatingActionButton(onClick = onAdd) { Icon(Icons.Default.Add, null) } }
    ) { padding ->
        if (state.items.isEmpty()) {
            Box(Modifier.fillMaxSize().padding(padding), contentAlignment = Alignment.Center) {
                Text("No sessions yet. Tap + to add.")
            }
        } else {
            LazyColumn(
                modifier = Modifier.fillMaxSize().padding(padding),
                contentPadding = PaddingValues(12.dp),
                verticalArrangement = Arrangement.spacedBy(8.dp)
            ) {
                items(state.items, key = { it.id }) { ws ->
                    SessionCard(
                        session = ws,
                        onEdit = { onEdit(ws.id) },
                        onDelete = { idToDelete = ws.id }
                    )
                }
            }
        }
    }

    idToDelete?.let { id ->
        ConfirmDeleteDialog(
            onConfirm = { vm.delete(id); idToDelete = null },
            onDismiss = { idToDelete = null }
        )
    }
}

@Composable
private fun SessionCard(
    session: WorkoutSession,
    onEdit: () -> Unit,
    onDelete: () -> Unit
) {
    ElevatedCard {
        Column(Modifier.padding(12.dp)) {
            Text("${session.date} • ${session.title}", style = MaterialTheme.typography.titleMedium)
            Text("${session.location} • RPE ${session.perceivedExertion} • ${session.status}")
            if (session.notes.isNotBlank()) Text(session.notes, style = MaterialTheme.typography.bodySmall)

            Row(Modifier.padding(top = 8.dp), horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                TextButton(onClick = onEdit) { Icon(Icons.Default.Edit, null); Text(" Edit") }
                TextButton(onClick = onDelete) { Icon(Icons.Default.Delete, null); Text(" Delete") }
            }
        }
    }
}
