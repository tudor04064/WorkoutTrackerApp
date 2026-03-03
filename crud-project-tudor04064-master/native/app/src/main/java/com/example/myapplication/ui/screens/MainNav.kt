package com.example.myapplication.ui.screens

import androidx.compose.foundation.layout.padding
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.FitnessCenter
import androidx.compose.material.icons.filled.ListAlt
import androidx.compose.material3.Icon
import androidx.compose.material3.NavigationBar
import androidx.compose.material3.NavigationBarItem
import androidx.compose.material3.Scaffold
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.ui.Modifier
import androidx.lifecycle.viewmodel.compose.viewModel
import androidx.navigation.NavHostController
import androidx.navigation.NavType
import androidx.navigation.compose.NavHost
import androidx.navigation.compose.composable
import androidx.navigation.compose.currentBackStackEntryAsState
import androidx.navigation.compose.rememberNavController
import androidx.navigation.navArgument
import com.example.myapplication.ui.screens.form.ExerciseFormScreen
import com.example.myapplication.ui.screens.list.ExerciseListScreen
import com.example.myapplication.ui.screens.sessions.SessionFormScreen
import com.example.myapplication.ui.screens.sessions.SessionListScreen
import com.example.myapplication.viewmodel.ExerciseViewModel
import com.example.myapplication.viewmodel.WorkoutSessionViewModel

object Routes {
    const val EX_LIST = "ex_list"
    const val EX_ADD  = "ex_add"
    const val EX_EDIT = "ex_edit/{id}"

    const val WS_LIST = "ws_list"
    const val WS_ADD  = "ws_add"
    const val WS_EDIT = "ws_edit/{id}"
}

@Composable
fun MainNav() {
    val nav = rememberNavController()
    val exVm: ExerciseViewModel = viewModel()
    val wsVm: WorkoutSessionViewModel = viewModel()

    Scaffold(
        bottomBar = {
            NavigationBar {
                val current = currentRoute(nav)
                NavigationBarItem(
                    selected = current == Routes.EX_LIST,
                    onClick = {
                        nav.navigate(Routes.EX_LIST) {
                            popUpTo(nav.graph.startDestinationId) { saveState = true }
                            launchSingleTop = true; restoreState = true
                        }
                    },
                    icon = { Icon(Icons.Filled.FitnessCenter, contentDescription = null) },
                    label = { Text("Exercises") }
                )
                NavigationBarItem(
                    selected = current == Routes.WS_LIST,
                    onClick = {
                        nav.navigate(Routes.WS_LIST) {
                            popUpTo(nav.graph.startDestinationId) { saveState = true }
                            launchSingleTop = true; restoreState = true
                        }
                    },
                    icon = { Icon(Icons.Filled.ListAlt, contentDescription = null) },
                    label = { Text("Sessions") }
                )
            }
        }
    ) { padding ->
        NavHost(
            navController = nav,
            startDestination = Routes.EX_LIST,
            modifier = Modifier.padding(padding)
        ) {
            // Exercises
            composable(Routes.EX_LIST) {
                ExerciseListScreen(
                    vm = exVm,
                    onAdd = { nav.navigate(Routes.EX_ADD) },
                    onEdit = { id -> nav.navigate("ex_edit/$id") }
                )
            }
            composable(Routes.EX_ADD) {
                ExerciseFormScreen(
                    title = "Add Exercise",
                    initial = null,
                    onSave = { exVm.add(it); nav.popBackStack() },
                    onCancel = { nav.popBackStack() }
                )
            }
            composable(
                route = Routes.EX_EDIT,
                arguments = listOf(navArgument("id") { type = NavType.IntType })
            ) { back ->
                val id = back.arguments?.getInt("id")!!
                ExerciseFormScreen(
                    title = "Edit Exercise",
                    initial = exVm.get(id),
                    onSave = { exVm.update(it); nav.popBackStack() },
                    onCancel = { nav.popBackStack() }
                )
            }

            // Sessions
            composable(Routes.WS_LIST) {
                SessionListScreen(
                    vm = wsVm,
                    onAdd = { nav.navigate(Routes.WS_ADD) },
                    onEdit = { id -> nav.navigate("ws_edit/$id") }
                )
            }
            composable(Routes.WS_ADD) {
                SessionFormScreen(
                    title = "Add Session",
                    initial = null,
                    onSave = { wsVm.add(it); nav.popBackStack() },
                    onCancel = { nav.popBackStack() }
                )
            }
            composable(
                route = Routes.WS_EDIT,
                arguments = listOf(navArgument("id") { type = NavType.IntType })
            ) { back ->
                val id = back.arguments?.getInt("id")!!
                SessionFormScreen(
                    title = "Edit Session",
                    initial = wsVm.get(id),
                    onSave = { wsVm.update(it); nav.popBackStack() },
                    onCancel = { nav.popBackStack() }
                )
            }
        }
    }
}

@Composable
private fun currentRoute(navController: NavHostController): String? {
    val navBackStackEntry by navController.currentBackStackEntryAsState()
    return navBackStackEntry?.destination?.route
}
