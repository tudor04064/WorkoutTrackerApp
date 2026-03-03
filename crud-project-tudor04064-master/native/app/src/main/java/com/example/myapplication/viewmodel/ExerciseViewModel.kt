package com.example.myapplication.viewmodel

import androidx.lifecycle.ViewModel
import com.example.myapplication.data.Exercise
import com.example.myapplication.data.ExerciseRepository
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.StateFlow

data class ExerciseUiState(val items: List<Exercise> = emptyList())

class ExerciseViewModel : ViewModel() {
    private val _state = MutableStateFlow(ExerciseUiState(ExerciseRepository.getAll()))
    val state: StateFlow<ExerciseUiState> = _state

    private fun refresh() {
        _state.value = ExerciseUiState(ExerciseRepository.getAll())
    }

    fun add(e: Exercise) {
        ExerciseRepository.add(e)
        refresh()
    }

    fun update(e: Exercise) {
        ExerciseRepository.update(e)
        refresh()
    }

    fun delete(id: Int) {
        ExerciseRepository.deleteById(id)
        refresh()
    }

    fun get(id: Int): Exercise? = ExerciseRepository.getById(id)
}
