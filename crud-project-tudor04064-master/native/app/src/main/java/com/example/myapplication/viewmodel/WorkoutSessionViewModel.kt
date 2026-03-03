package com.example.myapplication.viewmodel

import androidx.lifecycle.ViewModel
import com.example.myapplication.data.WorkoutSession
import com.example.myapplication.data.WorkoutSessionRepository
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.StateFlow

data class WorkoutSessionUiState(val items: List<WorkoutSession> = emptyList())

class WorkoutSessionViewModel : ViewModel() {
    private val _state = MutableStateFlow(WorkoutSessionUiState(WorkoutSessionRepository.getAll()))
    val state: StateFlow<WorkoutSessionUiState> = _state

    private fun refresh() { _state.value = WorkoutSessionUiState(WorkoutSessionRepository.getAll()) }

    fun add(ws: WorkoutSession) { WorkoutSessionRepository.add(ws); refresh() }
    fun update(ws: WorkoutSession) { WorkoutSessionRepository.update(ws); refresh() }
    fun delete(id: Int) { WorkoutSessionRepository.deleteById(id); refresh() }
    fun get(id: Int): WorkoutSession? = WorkoutSessionRepository.getById(id)
}
