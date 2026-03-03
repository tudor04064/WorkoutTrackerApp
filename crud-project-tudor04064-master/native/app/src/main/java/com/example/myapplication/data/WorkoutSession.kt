package com.example.myapplication.data

data class WorkoutSession(
    val id: Int,
    var date: String,            // "YYYY-MM-DD"
    var title: String,
    var location: String,
    var perceivedExertion: Int,  // 1..10
    var notes: String,
    var status: String           // "draft" or "completed"
)
