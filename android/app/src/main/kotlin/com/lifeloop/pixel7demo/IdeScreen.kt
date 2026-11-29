package com.lifeloop.pixel7demo

import androidx.compose.foundation.Canvas
import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxHeight
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.foundation.verticalScroll
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.geometry.CornerRadius
import androidx.compose.ui.geometry.Offset
import androidx.compose.ui.geometry.Size
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.Path
import androidx.compose.ui.graphics.drawscope.Stroke
import androidx.compose.ui.text.AnnotatedString
import androidx.compose.ui.text.SpanStyle
import androidx.compose.ui.text.buildAnnotatedString
import androidx.compose.ui.text.font.FontFamily
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.text.style.TextOverflow
import androidx.compose.ui.text.withStyle
import androidx.compose.ui.tooling.preview.Preview
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp

private val IdeBackground = Color(0xFF1E1B24)
private val IdeHeaderBg = Color(0xFF282436)
private val IdeSidebarBg = Color(0xFF191722)
private val IdeToolRailBg = Color(0xFF211E2C)
private val IdeActiveTabBg = Color(0xFF2D283E)
private val IdeInactiveTabBg = Color(0xFF1E1B28)
private val IdeSelectedItemBackground = Color(0xFF2E3354)
private val IdeBorderColor = Color(0xFF2A2737)
private val IdeTextPrimary = Color(0xFFE2E2E8)
private val IdeTextMuted = Color(0xFF8B889D)
private val IdeLineNumberColor = Color(0xFF5C6370)
private val IdeAccentBlue = Color(0xFF5680E9)

private val CodeKeyword = Color(0xFFC678DD)
private val CodeClass = Color(0xFFE5C07B)
private val CodeFunction = Color(0xFF61AFEF)
private val CodeParam = Color(0xFFABB2BF)
private val CodeString = Color(0xFF98C379)
private val CodePunctuation = Color(0xFFABB2BF)

@Composable
fun IdeScreen(
    modifier: Modifier = Modifier
) {
    Column(
        modifier = modifier
            .fillMaxSize()
            .background(IdeBackground)
    ) {
        IdeTopAppBar()
        Row(
            modifier = Modifier
                .fillMaxWidth()
                .weight(1f)
        ) {
            IdeLeftToolRail()
            IdeProjectTreeSidebar()
            Column(
                modifier = Modifier
                    .weight(1f)
                    .fillMaxHeight()
            ) {
                IdeEditorArea(modifier = Modifier.weight(1f))
                IdeBottomPanel()
            }
            IdeRightToolRail()
        }
        IdeStatusBar()
    }
}

@Composable
private fun IdeTopAppBar(
    modifier: Modifier = Modifier
) {
    Row(
        modifier = modifier
            .fillMaxWidth()
            .height(40.dp)
            .background(IdeHeaderBg)
            .border(width = 0.5.dp, color = IdeBorderColor)
            .padding(horizontal = 8.dp),
        verticalAlignment = Alignment.CenterVertically
    ) {
        Box(
            modifier = Modifier.size(24.dp),
            contentAlignment = Alignment.Center
        ) {
            MenuCanvasIcon(tint = IdeTextMuted)
            Box(
                modifier = Modifier
                    .size(6.dp)
                    .align(Alignment.TopEnd)
                    .background(Color.Red, CircleShape)
            )
        }
        Spacer(modifier = Modifier.width(8.dp))
        Box(
            modifier = Modifier
                .size(20.dp)
                .background(Color(0xFFBA68C8), CircleShape),
            contentAlignment = Alignment.Center
        ) {
            Text(
                text = "A",
                color = Color.White,
                fontSize = 11.sp,
                fontWeight = FontWeight.Bold
            )
        }
        Spacer(modifier = Modifier.width(4.dp))
        Text(
            text = "ai39a",
            color = IdeTextPrimary,
            fontSize = 12.sp,
            fontWeight = FontWeight.Medium
        )
        ChevronDownCanvas(modifier = Modifier.size(12.dp), tint = IdeTextMuted)

        Spacer(modifier = Modifier.width(8.dp))
        Box(
            modifier = Modifier
                .width(1.dp)
                .height(16.dp)
                .background(IdeBorderColor)
        )
        Spacer(modifier = Modifier.width(8.dp))

        GitBranchCanvasIcon(modifier = Modifier.size(14.dp), tint = IdeTextMuted)
        Spacer(modifier = Modifier.width(4.dp))
        Text(
            text = "main",
            color = IdeTextPrimary,
            fontSize = 12.sp
        )
        ChevronDownCanvas(modifier = Modifier.size(12.dp), tint = IdeTextMuted)

        Spacer(modifier = Modifier.weight(1f))

        DropdownPill(text = "Select Device")
        Spacer(modifier = Modifier.width(6.dp))
        DropdownPill(text = "Edge (web)", icon = { FlutterCanvasIcon(Modifier.size(12.dp)) })
        Spacer(modifier = Modifier.width(8.dp))

        PlayCanvasIcon(modifier = Modifier.size(16.dp))
        Spacer(modifier = Modifier.width(8.dp))
        BugCanvasIcon(modifier = Modifier.size(16.dp), tint = Color(0xFF4CAF50))
        Spacer(modifier = Modifier.width(8.dp))
        StopCanvasIcon(modifier = Modifier.size(14.dp))
        Spacer(modifier = Modifier.width(8.dp))
        SyncCanvasIcon(modifier = Modifier.size(14.dp), tint = IdeTextMuted)

        Spacer(modifier = Modifier.weight(1f))

        SearchCanvasIcon(modifier = Modifier.size(16.dp), tint = IdeTextMuted)
        Spacer(modifier = Modifier.width(10.dp))
        SettingsCanvasIcon(modifier = Modifier.size(16.dp), tint = IdeTextMuted)
        Spacer(modifier = Modifier.width(10.dp))

        Box(
            modifier = Modifier
                .size(20.dp)
                .background(Color(0xFF29B6F6), CircleShape),
            contentAlignment = Alignment.Center
        ) {
            Text(
                text = "B",
                color = Color.White,
                fontSize = 11.sp,
                fontWeight = FontWeight.Bold
            )
        }

        Spacer(modifier = Modifier.width(12.dp))
        Text(text = "─", color = IdeTextMuted, fontSize = 12.sp)
        Spacer(modifier = Modifier.width(8.dp))
        Text(text = "☐", color = IdeTextMuted, fontSize = 12.sp)
        Spacer(modifier = Modifier.width(8.dp))
        Text(text = "✕", color = IdeTextMuted, fontSize = 12.sp)
    }
}

@Composable
private fun DropdownPill(
    text: String,
    modifier: Modifier = Modifier,
    icon: (@Composable () -> Unit)? = null
) {
    Row(
        modifier = modifier
            .background(Color(0xFF1E1B28), RoundedCornerShape(4.dp))
            .border(0.5.dp, IdeBorderColor, RoundedCornerShape(4.dp))
            .padding(horizontal = 8.dp, vertical = 4.dp),
        verticalAlignment = Alignment.CenterVertically
    ) {
        if (icon != null) {
            icon()
            Spacer(modifier = Modifier.width(4.dp))
        }
        Text(text = text, color = IdeTextPrimary, fontSize = 12.sp)
        Spacer(modifier = Modifier.width(4.dp))
        ChevronDownCanvas(modifier = Modifier.size(10.dp), tint = IdeTextMuted)
    }
}

@Composable
private fun IdeLeftToolRail(
    modifier: Modifier = Modifier
) {
    Column(
        modifier = modifier
            .width(44.dp)
            .fillMaxHeight()
            .background(IdeToolRailBg)
            .border(width = 0.5.dp, color = IdeBorderColor),
        horizontalAlignment = Alignment.CenterHorizontally
    ) {
        Spacer(modifier = Modifier.height(8.dp))
        Box(
            modifier = Modifier
                .size(32.dp)
                .background(IdeActiveTabBg, RoundedCornerShape(6.dp))
                .border(1.dp, IdeAccentBlue, RoundedCornerShape(6.dp)),
            contentAlignment = Alignment.Center
        ) {
            FilesCanvasIcon(modifier = Modifier.size(18.dp), tint = IdeTextPrimary)
        }
        Spacer(modifier = Modifier.height(12.dp))
        GitBranchCanvasIcon(modifier = Modifier.size(18.dp), tint = IdeTextMuted)
        Spacer(modifier = Modifier.height(16.dp))
        BugCanvasIcon(modifier = Modifier.size(18.dp), tint = IdeTextMuted)
        Spacer(modifier = Modifier.height(16.dp))
        SearchCanvasIcon(modifier = Modifier.size(18.dp), tint = IdeTextMuted)
        Spacer(modifier = Modifier.height(16.dp))
        Text(text = "•••", color = IdeTextMuted, fontSize = 12.sp)
    }
}

@Composable
private fun IdeProjectTreeSidebar(
    modifier: Modifier = Modifier
) {
    val scrollState = rememberScrollState()

    Column(
        modifier = modifier
            .width(250.dp)
            .fillMaxHeight()
            .background(IdeSidebarBg)
            .border(width = 0.5.dp, color = IdeBorderColor)
    ) {
        Row(
            modifier = Modifier
                .fillMaxWidth()
                .padding(horizontal = 8.dp, vertical = 6.dp),
            verticalAlignment = Alignment.CenterVertically
        ) {
            ChevronDownCanvas(modifier = Modifier.size(10.dp), tint = IdeTextMuted)
            Spacer(modifier = Modifier.width(4.dp))
            Text(
                text = "Project",
                color = IdeTextPrimary,
                fontSize = 12.sp,
                fontWeight = FontWeight.SemiBold
            )
            ChevronDownCanvas(modifier = Modifier.size(10.dp), tint = IdeTextMuted)
            Spacer(modifier = Modifier.weight(1f))
            Text(
                text = "―",
                color = IdeTextMuted,
                fontSize = 10.sp
            )
        }

        Column(
            modifier = Modifier
                .fillMaxSize()
                .verticalScroll(scrollState)
        ) {
            TreeItem(level = 0, isExpanded = true, isFolder = true, label = "ai39a", detail = "C:\\Users\\admin\\StudioProjects\\ai39a")
            TreeItem(level = 1, isExpanded = false, isFolder = true, label = ".dart_tool")
            TreeItem(level = 1, isExpanded = false, isFolder = true, label = ".idea")
            TreeItem(level = 1, isExpanded = false, isFolder = true, label = "android", detail = "[ai39a_android]")
            TreeItem(level = 1, isExpanded = false, isFolder = true, label = "assets")
            TreeItem(level = 1, isExpanded = false, isFolder = true, label = "build")

            TreeItem(level = 1, isExpanded = true, isFolder = true, label = "lib")
            TreeItem(level = 2, isExpanded = true, isFolder = true, label = "constants")
            TreeItem(level = 3, isExpanded = false, isFolder = false, label = "app_images.dart", isDart = true)

            TreeItem(level = 2, isExpanded = true, isFolder = true, label = "model")
            TreeItem(level = 3, isExpanded = false, isFolder = false, label = "Product_model.dart", isDart = true, labelColor = Color(0xFFE06C75))
            TreeItem(level = 3, isExpanded = false, isFolder = false, label = "user_model.dart", isDart = true, labelColor = Color(0xFFE06C75))

            TreeItem(level = 2, isExpanded = true, isFolder = true, label = "repository")
            TreeItem(level = 3, isExpanded = false, isFolder = false, label = "user_repo.dart", isDart = true, isSelected = true)

            TreeItem(level = 2, isExpanded = false, isFolder = true, label = "view")
            TreeItem(level = 2, isExpanded = true, isFolder = true, label = "viewmodel")
            TreeItem(level = 3, isExpanded = false, isFolder = false, label = "card_screen.dart", isDart = true)
            TreeItem(level = 3, isExpanded = false, isFolder = false, label = "main.dart", isDart = true)
            TreeItem(level = 3, isExpanded = false, isFolder = false, label = "profile_screen.dart", isDart = true)

            TreeItem(level = 1, isExpanded = false, isFolder = true, label = "test")

            TreeItem(level = 1, isExpanded = false, isFolder = false, label = ".flutter-plugins-dependencies")
            TreeItem(level = 1, isExpanded = false, isFolder = false, label = ".gitignore")
            TreeItem(level = 1, isExpanded = false, isFolder = false, label = ".metadata")
            TreeItem(level = 1, isExpanded = false, isFolder = false, label = "ai39a.iml")
            TreeItem(level = 1, isExpanded = false, isFolder = false, label = "analysis_options.yaml")
            TreeItem(level = 1, isExpanded = false, isFolder = false, label = "pubspec.lock")
            TreeItem(level = 1, isExpanded = false, isFolder = false, label = "pubspec.yaml")
            TreeItem(level = 1, isExpanded = false, isFolder = false, label = "README.md")
        }
    }
}

@Composable
private fun TreeItem(
    level: Int,
    isExpanded: Boolean,
    isFolder: Boolean,
    label: String,
    modifier: Modifier = Modifier,
    detail: String? = null,
    isDart: Boolean = false,
    isSelected: Boolean = false,
    labelColor: Color? = null
) {
    val paddingStart = (level * 12 + 4).dp
    val background = if (isSelected) IdeSelectedItemBackground else Color.Transparent

    Row(
        modifier = modifier
            .fillMaxWidth()
            .background(background)
            .padding(start = paddingStart, end = 8.dp, top = 2.dp, bottom = 2.dp),
        verticalAlignment = Alignment.CenterVertically
    ) {
        if (isFolder) {
            if (isExpanded) {
                ChevronDownCanvas(modifier = Modifier.size(10.dp), tint = IdeTextMuted)
            } else {
                ChevronRightCanvas(modifier = Modifier.size(10.dp), tint = IdeTextMuted)
            }
            Spacer(modifier = Modifier.width(4.dp))
            FolderCanvasIcon(modifier = Modifier.size(12.dp))
        } else {
            Spacer(modifier = Modifier.width(14.dp))
            if (isDart) {
                FlutterCanvasIcon(modifier = Modifier.size(12.dp))
            } else {
                FileCanvasIcon(modifier = Modifier.size(12.dp))
            }
        }
        Spacer(modifier = Modifier.width(6.dp))

        Text(
            text = label,
            color = labelColor ?: if (isSelected) Color.White else IdeTextPrimary,
            fontSize = 12.sp,
            maxLines = 1,
            overflow = TextOverflow.Ellipsis
        )

        if (detail != null) {
            Spacer(modifier = Modifier.width(4.dp))
            Text(
                text = detail,
                color = IdeTextMuted,
                fontSize = 11.sp,
                maxLines = 1,
                overflow = TextOverflow.Ellipsis
            )
        }
    }
}

@Composable
private fun IdeEditorArea(
    modifier: Modifier = Modifier
) {
    Column(
        modifier = modifier
            .fillMaxWidth()
            .background(IdeBackground)
    ) {
        Row(
            modifier = Modifier
                .fillMaxWidth()
                .height(32.dp)
                .background(IdeInactiveTabBg)
                .border(width = 0.5.dp, color = IdeBorderColor),
            verticalAlignment = Alignment.CenterVertically
        ) {
            EditorTab(label = "framework.dart")
            EditorTab(label = "pubspec.yaml", isYaml = true)
            EditorTab(label = "user_model.dart", isDart = true, labelColor = Color(0xFFE06C75))
            EditorTab(label = "Product_model.dart", isDart = true, labelColor = Color(0xFFE06C75))
            EditorTab(
                label = "user_repo.dart",
                isDart = true,
                isActive = true,
                showClose = true
            )
            Spacer(modifier = Modifier.weight(1f))
            CheckCanvasIcon(modifier = Modifier.size(14.dp), tint = Color(0xFF4CAF50))
            Spacer(modifier = Modifier.width(8.dp))
        }

        Row(
            modifier = Modifier
                .fillMaxWidth()
                .weight(1f)
        ) {
            Column(
                modifier = Modifier
                    .width(36.dp)
                    .fillMaxHeight()
                    .background(IdeBackground)
                    .padding(top = 8.dp, end = 8.dp),
                horizontalAlignment = Alignment.End
            ) {
                (1..16).forEach { line ->
                    Text(
                        text = line.toString(),
                        color = IdeLineNumberColor,
                        fontSize = 12.sp,
                        fontFamily = FontFamily.Monospace,
                        lineHeight = 20.sp
                    )
                }
            }

            Column(
                modifier = Modifier
                    .weight(1f)
                    .fillMaxHeight()
                    .padding(top = 8.dp, start = 8.dp)
            ) {
                CodeLine(getLine1AnnotatedString())
                CodeLine(AnnotatedString(""))
                CodeLine(getLine3AnnotatedString())
                CodeLine(getLine4AnnotatedString())
                CodeLine(AnnotatedString(""))
                CodeLine(getLine6AnnotatedString())
                CodeLine(getLine7AnnotatedString())
                CodeLine(getLine8AnnotatedString())
                CodeLine(getLine9AnnotatedString())
                CodeLine(AnnotatedString(""))
                CodeLine(getLine11AnnotatedString())
                CodeLine(getLine12AnnotatedString())
                CodeLine(getLine13AnnotatedString())
                CodeLine(getLine14AnnotatedString())
                CodeLine(getLine15AnnotatedString())
                CodeLine(getLine16AnnotatedString())
            }
        }

        Row(
            modifier = Modifier
                .fillMaxWidth()
                .height(24.dp)
                .background(IdeHeaderBg)
                .border(width = 0.5.dp, color = IdeBorderColor)
                .padding(horizontal = 8.dp),
            verticalAlignment = Alignment.CenterVertically
        ) {
            Box(
                modifier = Modifier
                    .size(12.dp)
                    .background(Color(0xFF61AFEF), CircleShape),
                contentAlignment = Alignment.Center
            ) {
                Text(text = "c", color = Color.Black, fontSize = 8.sp, fontWeight = FontWeight.Bold)
            }
            Spacer(modifier = Modifier.width(6.dp))
            Text(
                text = "UserRepo",
                color = IdeTextPrimary,
                fontSize = 11.sp
            )
        }
    }
}

@Composable
private fun EditorTab(
    label: String,
    modifier: Modifier = Modifier,
    isActive: Boolean = false,
    isDart: Boolean = false,
    isYaml: Boolean = false,
    showClose: Boolean = false,
    labelColor: Color? = null
) {
    val bg = if (isActive) IdeActiveTabBg else IdeInactiveTabBg

    Box(
        modifier = modifier
            .fillMaxHeight()
            .background(bg)
            .border(width = 0.5.dp, color = IdeBorderColor)
            .padding(horizontal = 10.dp),
        contentAlignment = Alignment.Center
    ) {
        if (isActive) {
            Box(
                modifier = Modifier
                    .fillMaxWidth()
                    .height(2.dp)
                    .background(IdeAccentBlue)
                    .align(Alignment.TopCenter)
            )
        }
        Row(
            verticalAlignment = Alignment.CenterVertically
        ) {
            if (isYaml) {
                FileCanvasIcon(modifier = Modifier.size(12.dp))
                Spacer(modifier = Modifier.width(4.dp))
            } else if (isDart) {
                FlutterCanvasIcon(modifier = Modifier.size(12.dp))
                Spacer(modifier = Modifier.width(4.dp))
            }
            Text(
                text = label,
                color = labelColor ?: if (isActive) IdeTextPrimary else IdeTextMuted,
                fontSize = 12.sp
            )
            if (showClose) {
                Spacer(modifier = Modifier.width(6.dp))
                CloseCanvasIcon(modifier = Modifier.size(10.dp), tint = IdeTextMuted)
            }
        }
    }
}

@Composable
private fun CodeLine(
    text: AnnotatedString,
    modifier: Modifier = Modifier
) {
    Text(
        text = text,
        fontSize = 12.sp,
        fontFamily = FontFamily.Monospace,
        lineHeight = 20.sp,
        modifier = modifier
    )
}

@Composable
private fun IdeBottomPanel(
    modifier: Modifier = Modifier
) {
    Column(
        modifier = modifier
            .fillMaxWidth()
            .height(160.dp)
            .background(IdeSidebarBg)
            .border(width = 0.5.dp, color = IdeBorderColor)
    ) {
        Row(
            modifier = Modifier
                .fillMaxWidth()
                .height(30.dp)
                .background(IdeHeaderBg)
                .padding(horizontal = 8.dp),
            verticalAlignment = Alignment.CenterVertically
        ) {
            Text(
                text = "Problems",
                color = IdeTextPrimary,
                fontSize = 12.sp,
                fontWeight = FontWeight.Medium
            )
            Spacer(modifier = Modifier.width(16.dp))
            Text(
                text = "File",
                color = IdeTextMuted,
                fontSize = 12.sp
            )
            Spacer(modifier = Modifier.width(16.dp))
            Text(
                text = "Project Errors",
                color = IdeTextMuted,
                fontSize = 12.sp
            )
            Spacer(modifier = Modifier.weight(1f))
            Text(text = "⋮", color = IdeTextMuted, fontSize = 12.sp)
        }

        Box(
            modifier = Modifier
                .fillMaxSize()
                .padding(16.dp),
            contentAlignment = Alignment.Center
        ) {
            Text(
                text = "No problems in user_repo.dart",
                color = IdeTextMuted,
                fontSize = 12.sp
            )
        }
    }
}

@Composable
private fun IdeRightToolRail(
    modifier: Modifier = Modifier
) {
    Column(
        modifier = modifier
            .width(32.dp)
            .fillMaxHeight()
            .background(IdeToolRailBg)
            .border(width = 0.5.dp, color = IdeBorderColor)
            .padding(vertical = 8.dp),
        horizontalAlignment = Alignment.CenterHorizontally
    ) {
        FlutterCanvasIcon(modifier = Modifier.size(16.dp))
        Spacer(modifier = Modifier.height(16.dp))
        SettingsCanvasIcon(modifier = Modifier.size(16.dp), tint = IdeTextMuted)
    }
}

@Composable
private fun IdeStatusBar(
    modifier: Modifier = Modifier
) {
    Row(
        modifier = modifier
            .fillMaxWidth()
            .height(22.dp)
            .background(IdeToolRailBg)
            .border(width = 0.5.dp, color = IdeBorderColor)
            .padding(horizontal = 8.dp),
        verticalAlignment = Alignment.CenterVertically
    ) {
        Box(
            modifier = Modifier
                .size(10.dp)
                .background(Color(0xFF61AFEF), CircleShape)
        )
        Spacer(modifier = Modifier.width(6.dp))
        Text(
            text = "ai39a > lib > repository > user_repo.dart",
            color = IdeTextMuted,
            fontSize = 11.sp
        )
        Spacer(modifier = Modifier.weight(1f))
        Text(
            text = "16:2   CRLF   UTF-8   2 spaces",
            color = IdeTextMuted,
            fontSize = 11.sp
        )
    }
}

private fun getLine1AnnotatedString(): AnnotatedString = buildAnnotatedString {
    withStyle(SpanStyle(color = CodeKeyword)) { append("import ") }
    withStyle(SpanStyle(color = CodeString)) { append("'../model/user_model.dart'") }
    withStyle(SpanStyle(color = CodePunctuation)) { append(";") }
}

private fun getLine3AnnotatedString(): AnnotatedString = buildAnnotatedString {
    withStyle(SpanStyle(color = CodeKeyword)) { append("abstract class ") }
    withStyle(SpanStyle(color = CodeClass)) { append("UserRepo ") }
    withStyle(SpanStyle(color = CodePunctuation)) { append("{") }
}

private fun getLine4AnnotatedString(): AnnotatedString = buildAnnotatedString {
    append("  ")
    withStyle(SpanStyle(color = CodeClass)) { append("String?") }
    append(" ")
    withStyle(SpanStyle(color = CodeFunction)) { append("attendance") }
    withStyle(SpanStyle(color = CodePunctuation)) { append("(") }
    withStyle(SpanStyle(color = CodeClass)) { append("String ") }
    withStyle(SpanStyle(color = CodeParam)) { append("name") }
    withStyle(SpanStyle(color = CodePunctuation)) { append(");") }
}

private fun getLine6AnnotatedString(): AnnotatedString = buildAnnotatedString {
    append("  ")
    withStyle(SpanStyle(color = CodeKeyword)) { append("Future") }
    withStyle(SpanStyle(color = CodePunctuation)) { append("<") }
    withStyle(SpanStyle(color = CodeClass)) { append("String") }
    withStyle(SpanStyle(color = CodePunctuation)) { append("> ") }
    withStyle(SpanStyle(color = CodeFunction)) { append("login") }
    withStyle(SpanStyle(color = CodePunctuation)) { append("(") }
    withStyle(SpanStyle(color = CodeClass)) { append("String ") }
    withStyle(SpanStyle(color = CodeParam)) { append("email") }
    withStyle(SpanStyle(color = CodePunctuation)) { append(", ") }
    withStyle(SpanStyle(color = CodeClass)) { append("String ") }
    withStyle(SpanStyle(color = CodeParam)) { append("password") }
    withStyle(SpanStyle(color = CodePunctuation)) { append(");") }
}

private fun getLine7AnnotatedString(): AnnotatedString = buildAnnotatedString {
    append("  ")
    withStyle(SpanStyle(color = CodeKeyword)) { append("Future") }
    withStyle(SpanStyle(color = CodePunctuation)) { append("<") }
    withStyle(SpanStyle(color = CodeKeyword)) { append("void") }
    withStyle(SpanStyle(color = CodePunctuation)) { append("> ") }
    withStyle(SpanStyle(color = CodeFunction)) { append("register") }
    withStyle(SpanStyle(color = CodePunctuation)) { append("(") }
    withStyle(SpanStyle(color = CodeClass)) { append("String ") }
    withStyle(SpanStyle(color = CodeParam)) { append("email") }
    withStyle(SpanStyle(color = CodePunctuation)) { append(", ") }
    withStyle(SpanStyle(color = CodeClass)) { append("String ") }
    withStyle(SpanStyle(color = CodeParam)) { append("password") }
    withStyle(SpanStyle(color = CodePunctuation)) { append(");") }
}

private fun getLine8AnnotatedString(): AnnotatedString = buildAnnotatedString {
    append("  ")
    withStyle(SpanStyle(color = CodeKeyword)) { append("Future") }
    withStyle(SpanStyle(color = CodePunctuation)) { append("<") }
    withStyle(SpanStyle(color = CodeKeyword)) { append("void") }
    withStyle(SpanStyle(color = CodePunctuation)) { append("> ") }
    withStyle(SpanStyle(color = CodeFunction)) { append("addUser") }
    withStyle(SpanStyle(color = CodePunctuation)) { append("(") }
    withStyle(SpanStyle(color = CodeClass)) { append("UserModel ") }
    withStyle(SpanStyle(color = CodeParam)) { append("user") }
    withStyle(SpanStyle(color = CodePunctuation)) { append(");") }
}

private fun getLine9AnnotatedString(): AnnotatedString = buildAnnotatedString {
    append("  ")
    withStyle(SpanStyle(color = CodeKeyword)) { append("Future") }
    withStyle(SpanStyle(color = CodePunctuation)) { append("<") }
    withStyle(SpanStyle(color = CodeKeyword)) { append("void") }
    withStyle(SpanStyle(color = CodePunctuation)) { append("> ") }
    withStyle(SpanStyle(color = CodeFunction)) { append("forgetPassword") }
    withStyle(SpanStyle(color = CodePunctuation)) { append("(") }
    withStyle(SpanStyle(color = CodeClass)) { append("String ") }
    withStyle(SpanStyle(color = CodeParam)) { append("email") }
    withStyle(SpanStyle(color = CodePunctuation)) { append(");") }
}

private fun getLine11AnnotatedString(): AnnotatedString = buildAnnotatedString {
    append("  ")
    withStyle(SpanStyle(color = CodeKeyword)) { append("Future") }
    withStyle(SpanStyle(color = CodePunctuation)) { append("<") }
    withStyle(SpanStyle(color = CodeKeyword)) { append("void") }
    withStyle(SpanStyle(color = CodePunctuation)) { append("> ") }
    withStyle(SpanStyle(color = CodeFunction)) { append("editProfile") }
    withStyle(SpanStyle(color = CodePunctuation)) { append("(") }
    withStyle(SpanStyle(color = CodeClass)) { append("String ") }
    withStyle(SpanStyle(color = CodeParam)) { append("id") }
    withStyle(SpanStyle(color = CodePunctuation)) { append(", ") }
    withStyle(SpanStyle(color = CodeClass)) { append("UserModel ") }
    withStyle(SpanStyle(color = CodeParam)) { append("model") }
    withStyle(SpanStyle(color = CodePunctuation)) { append(");") }
}

private fun getLine12AnnotatedString(): AnnotatedString = buildAnnotatedString {
    append("  ")
    withStyle(SpanStyle(color = CodeKeyword)) { append("Future") }
    withStyle(SpanStyle(color = CodePunctuation)) { append("<") }
    withStyle(SpanStyle(color = CodeKeyword)) { append("void") }
    withStyle(SpanStyle(color = CodePunctuation)) { append("> ") }
    withStyle(SpanStyle(color = CodeFunction)) { append("deleteUser") }
    withStyle(SpanStyle(color = CodePunctuation)) { append("(") }
    withStyle(SpanStyle(color = CodeClass)) { append("String ") }
    withStyle(SpanStyle(color = CodeParam)) { append("id") }
    withStyle(SpanStyle(color = CodePunctuation)) { append(");") }
}

private fun getLine13AnnotatedString(): AnnotatedString = buildAnnotatedString {
    append("  ")
    withStyle(SpanStyle(color = CodeKeyword)) { append("Future") }
    withStyle(SpanStyle(color = CodePunctuation)) { append("<") }
    withStyle(SpanStyle(color = CodeClass)) { append("UserModel?") }
    withStyle(SpanStyle(color = CodePunctuation)) { append("> ") }
    withStyle(SpanStyle(color = CodeFunction)) { append("getUserById") }
    withStyle(SpanStyle(color = CodePunctuation)) { append("(") }
    withStyle(SpanStyle(color = CodeClass)) { append("String ") }
    withStyle(SpanStyle(color = CodeParam)) { append("id") }
    withStyle(SpanStyle(color = CodePunctuation)) { append(");") }
}

private fun getLine14AnnotatedString(): AnnotatedString = buildAnnotatedString {
    append("  ")
    withStyle(SpanStyle(color = CodeKeyword)) { append("Future") }
    withStyle(SpanStyle(color = CodePunctuation)) { append("<") }
    withStyle(SpanStyle(color = CodeClass)) { append("List") }
    withStyle(SpanStyle(color = CodePunctuation)) { append("<") }
    withStyle(SpanStyle(color = CodeClass)) { append("UserModel") }
    withStyle(SpanStyle(color = CodePunctuation)) { append(">> ") }
    withStyle(SpanStyle(color = CodeFunction)) { append("getAllUser") }
    withStyle(SpanStyle(color = CodePunctuation)) { append("();") }
}

private fun getLine15AnnotatedString(): AnnotatedString = buildAnnotatedString {
    append("  ")
    withStyle(SpanStyle(color = CodeKeyword)) { append("Future") }
    withStyle(SpanStyle(color = CodePunctuation)) { append("<") }
    withStyle(SpanStyle(color = CodeKeyword)) { append("void") }
    withStyle(SpanStyle(color = CodePunctuation)) { append("> ") }
    withStyle(SpanStyle(color = CodeFunction)) { append("logout") }
    withStyle(SpanStyle(color = CodePunctuation)) { append("();") }
}

private fun getLine16AnnotatedString(): AnnotatedString = buildAnnotatedString {
    withStyle(SpanStyle(color = CodePunctuation)) { append("}") }
}

@Composable
private fun MenuCanvasIcon(
    modifier: Modifier = Modifier,
    tint: Color = IdeTextMuted
) {
    Canvas(modifier = modifier.size(14.dp)) {
        val w = size.width
        val h = size.height
        val strokeWidth = 1.5.dp.toPx()
        drawLine(tint, Offset(0f, h * 0.25f), Offset(w, h * 0.25f), strokeWidth)
        drawLine(tint, Offset(0f, h * 0.5f), Offset(w, h * 0.5f), strokeWidth)
        drawLine(tint, Offset(0f, h * 0.75f), Offset(w, h * 0.75f), strokeWidth)
    }
}

@Composable
private fun ChevronDownCanvas(
    modifier: Modifier = Modifier,
    tint: Color = IdeTextMuted
) {
    Canvas(modifier = modifier) {
        val w = size.width
        val h = size.height
        val path = Path().apply {
            moveTo(w * 0.2f, h * 0.35f)
            lineTo(w * 0.5f, h * 0.65f)
            lineTo(w * 0.8f, h * 0.35f)
        }
        drawPath(path, tint, style = Stroke(width = 1.5.dp.toPx()))
    }
}

@Composable
private fun ChevronRightCanvas(
    modifier: Modifier = Modifier,
    tint: Color = IdeTextMuted
) {
    Canvas(modifier = modifier) {
        val w = size.width
        val h = size.height
        val path = Path().apply {
            moveTo(w * 0.35f, h * 0.2f)
            lineTo(w * 0.65f, h * 0.5f)
            lineTo(w * 0.35f, h * 0.8f)
        }
        drawPath(path, tint, style = Stroke(width = 1.5.dp.toPx()))
    }
}

@Composable
private fun FolderCanvasIcon(
    modifier: Modifier = Modifier
) {
    Canvas(modifier = modifier) {
        val w = size.width
        val h = size.height
        val path = Path().apply {
            moveTo(0f, h * 0.3f)
            lineTo(w * 0.4f, h * 0.3f)
            lineTo(w * 0.55f, h * 0.45f)
            lineTo(w, h * 0.45f)
            lineTo(w, h * 0.9f)
            lineTo(0f, h * 0.9f)
            close()
        }
        drawPath(path, Color(0xFFE0AF68))
    }
}

@Composable
private fun FileCanvasIcon(
    modifier: Modifier = Modifier,
    tint: Color = IdeTextMuted
) {
    Canvas(modifier = modifier) {
        val w = size.width
        val h = size.height
        val path = Path().apply {
            moveTo(w * 0.15f, 0f)
            lineTo(w * 0.65f, 0f)
            lineTo(w * 0.85f, h * 0.25f)
            lineTo(w * 0.85f, h)
            lineTo(w * 0.15f, h)
            close()
        }
        drawPath(path, tint, style = Stroke(width = 1.2.dp.toPx()))
    }
}

@Composable
private fun FlutterCanvasIcon(
    modifier: Modifier = Modifier
) {
    Canvas(modifier = modifier) {
        val w = size.width
        val h = size.height
        val path1 = Path().apply {
            moveTo(w * 0.55f, 0f)
            lineTo(w, 0f)
            lineTo(w * 0.35f, h * 0.65f)
            lineTo(w * 0.1f, h * 0.4f)
            close()
        }
        val path2 = Path().apply {
            moveTo(w * 0.5f, h * 0.5f)
            lineTo(w * 0.75f, h * 0.75f)
            lineTo(w * 0.5f, h)
            lineTo(w * 0.25f, h * 0.75f)
            close()
        }
        drawPath(path1, Color(0xFF40C4FF))
        drawPath(path2, Color(0xFF0288D1))
    }
}

@Composable
private fun PlayCanvasIcon(
    modifier: Modifier = Modifier
) {
    Canvas(modifier = modifier) {
        val w = size.width
        val h = size.height
        val path = Path().apply {
            moveTo(w * 0.2f, h * 0.15f)
            lineTo(w * 0.85f, h * 0.5f)
            lineTo(w * 0.2f, h * 0.85f)
            close()
        }
        drawPath(path, Color(0xFF4CAF50))
    }
}

@Composable
private fun BugCanvasIcon(
    modifier: Modifier = Modifier,
    tint: Color = Color(0xFF4CAF50)
) {
    Canvas(modifier = modifier) {
        val w = size.width
        val h = size.height
        drawOval(tint, topLeft = Offset(w * 0.25f, h * 0.25f), size = Size(w * 0.5f, h * 0.6f))
        drawLine(tint, Offset(w * 0.1f, h * 0.35f), Offset(w * 0.9f, h * 0.35f), 1.5.dp.toPx())
        drawLine(tint, Offset(w * 0.1f, h * 0.55f), Offset(w * 0.9f, h * 0.55f), 1.5.dp.toPx())
        drawLine(tint, Offset(w * 0.15f, h * 0.75f), Offset(w * 0.85f, h * 0.75f), 1.5.dp.toPx())
    }
}

@Composable
private fun StopCanvasIcon(
    modifier: Modifier = Modifier
) {
    Canvas(modifier = modifier) {
        val w = size.width
        val h = size.height
        drawRoundRect(Color(0xFFF44336), cornerRadius = CornerRadius(2.dp.toPx(), 2.dp.toPx()))
    }
}

@Composable
private fun SyncCanvasIcon(
    modifier: Modifier = Modifier,
    tint: Color = IdeTextMuted
) {
    Canvas(modifier = modifier) {
        val w = size.width
        val h = size.height
        drawArc(
            color = tint,
            startAngle = 30f,
            sweepAngle = 280f,
            useCenter = false,
            style = Stroke(width = 1.5.dp.toPx())
        )
    }
}

@Composable
private fun CloseCanvasIcon(
    modifier: Modifier = Modifier,
    tint: Color = IdeTextMuted
) {
    Canvas(modifier = modifier) {
        val w = size.width
        val h = size.height
        val stroke = 1.5.dp.toPx()
        drawLine(tint, Offset(0f, 0f), Offset(w, h), stroke)
        drawLine(tint, Offset(w, 0f), Offset(0f, h), stroke)
    }
}

@Composable
private fun CheckCanvasIcon(
    modifier: Modifier = Modifier,
    tint: Color = Color(0xFF4CAF50)
) {
    Canvas(modifier = modifier) {
        val w = size.width
        val h = size.height
        val path = Path().apply {
            moveTo(w * 0.15f, h * 0.5f)
            lineTo(w * 0.45f, h * 0.8f)
            lineTo(w * 0.85f, h * 0.2f)
        }
        drawPath(path, tint, style = Stroke(width = 1.5.dp.toPx()))
    }
}

@Composable
private fun GitBranchCanvasIcon(
    modifier: Modifier = Modifier,
    tint: Color = IdeTextMuted
) {
    Canvas(modifier = modifier) {
        val w = size.width
        val h = size.height
        val stroke = 1.5.dp.toPx()
        drawLine(tint, Offset(w * 0.3f, h * 0.2f), Offset(w * 0.3f, h * 0.8f), stroke)
        drawCircle(tint, radius = 2.dp.toPx(), center = Offset(w * 0.3f, h * 0.2f))
        drawCircle(tint, radius = 2.dp.toPx(), center = Offset(w * 0.3f, h * 0.8f))
        val path = Path().apply {
            moveTo(w * 0.3f, h * 0.5f)
            quadraticBezierTo(w * 0.6f, h * 0.5f, w * 0.7f, h * 0.35f)
        }
        drawPath(path, tint, style = Stroke(width = stroke))
        drawCircle(tint, radius = 2.dp.toPx(), center = Offset(w * 0.7f, h * 0.35f))
    }
}

@Composable
private fun FilesCanvasIcon(
    modifier: Modifier = Modifier,
    tint: Color = IdeAccentBlue
) {
    Canvas(modifier = modifier) {
        val w = size.width
        val h = size.height
        val stroke = 1.2.dp.toPx()
        drawRect(tint, topLeft = Offset(0f, h * 0.2f), size = Size(w * 0.7f, h * 0.75f), style = Stroke(width = stroke))
        drawRect(tint, topLeft = Offset(w * 0.25f, 0f), size = Size(w * 0.7f, h * 0.75f), style = Stroke(width = stroke))
    }
}

@Composable
private fun SearchCanvasIcon(
    modifier: Modifier = Modifier,
    tint: Color = IdeTextMuted
) {
    Canvas(modifier = modifier) {
        val w = size.width
        val h = size.height
        val stroke = 1.5.dp.toPx()
        drawCircle(tint, radius = w * 0.3f, center = Offset(w * 0.4f, h * 0.4f), style = Stroke(width = stroke))
        drawLine(tint, Offset(w * 0.6f, h * 0.6f), Offset(w * 0.85f, h * 0.85f), strokeWidth = stroke)
    }
}

@Composable
private fun SettingsCanvasIcon(
    modifier: Modifier = Modifier,
    tint: Color = IdeTextMuted
) {
    Canvas(modifier = modifier) {
        val w = size.width
        val h = size.height
        val stroke = 1.5.dp.toPx()
        drawCircle(tint, radius = w * 0.35f, center = Offset(w * 0.5f, h * 0.5f), style = Stroke(width = stroke))
        drawCircle(tint, radius = w * 0.15f, center = Offset(w * 0.5f, h * 0.5f), style = Stroke(width = stroke))
    }
}

@Preview(showBackground = true, widthDp = 1280, heightDp = 720)
@Composable
private fun IdeScreenPreview() {
    MaterialTheme {
        IdeScreen()
    }
}
