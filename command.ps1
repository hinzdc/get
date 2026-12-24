# --- Sembunyikan console pemanggil saat GUI tampil ---
$script:HiddenWindowHandle = [IntPtr]::Zero
if (-not ('CommandRunnerConsole' -as [type])) {
    Add-Type -Namespace '' -Name 'CommandRunnerConsole' -MemberDefinition @'
        [DllImport("kernel32.dll")] public static extern IntPtr GetConsoleWindow();
        [DllImport("user32.dll")] public static extern bool ShowWindow(IntPtr hWnd, int nCmdShow);
        [DllImport("user32.dll")] public static extern bool IsWindowVisible(IntPtr hWnd);
'@
}

function Hide-Console {
    # Proses hasil relaunch: console sudah disembunyikan proses pemanggil
    if ($env:COMMAND_RUNNER_CONSOLE_HIDDEN -eq '1') { return }
    try {
        $handle = [CommandRunnerConsole]::GetConsoleWindow()
        if ($handle -eq [IntPtr]::Zero -or -not [CommandRunnerConsole]::IsWindowVisible($handle)) {
            # Windows Terminal: jendela console-nya semu/tersembunyi, sembunyikan jendela Terminal-nya
            if ($env:WT_SESSION) {
                $procId = $PID
                for ($i = 0; $i -lt 5 -and $procId; $i++) {
                    $proc = Get-CimInstance Win32_Process -Filter "ProcessId = $procId" -ErrorAction SilentlyContinue
                    if (-not $proc) { break }
                    $procId = $proc.ParentProcessId
                    $parent = Get-Process -Id $procId -ErrorAction SilentlyContinue
                    if ($parent -and $parent.ProcessName -eq 'WindowsTerminal' -and $parent.MainWindowHandle -ne [IntPtr]::Zero) {
                        $handle = $parent.MainWindowHandle
                        break
                    }
                }
            }
        }
        if ($handle -ne [IntPtr]::Zero -and [CommandRunnerConsole]::IsWindowVisible($handle)) {
            [CommandRunnerConsole]::ShowWindow($handle, 0) | Out-Null   # SW_HIDE
            $script:HiddenWindowHandle = $handle
        }
    } catch { }
}

function Show-Console {
    if ($script:HiddenWindowHandle -ne [IntPtr]::Zero) {
        try { [CommandRunnerConsole]::ShowWindow($script:HiddenWindowHandle, 5) | Out-Null } catch { }   # SW_SHOW
        $script:HiddenWindowHandle = [IntPtr]::Zero
    }
}

# STA Relaunch Check (Crucial for any GUI)
if ([System.Threading.Thread]::CurrentThread.ApartmentState -ne 'STA') {
    $scriptPath = $MyInvocation.MyCommand.Path
    if (-not $scriptPath -or -not (Test-Path -LiteralPath $scriptPath)) {
        # Dijalankan lewat irm/iex: tidak ada file, simpan isi script ke temp lalu relaunch dari sana
        $scriptText = $null
        try { $scriptText = $MyInvocation.MyCommand.ScriptBlock.ToString() } catch { }
        if (-not [string]::IsNullOrWhiteSpace($scriptText)) {
            $scriptPath = Join-Path $env:TEMP "command-runner-$PID.ps1"
            # Encoding UTF8 di Windows PowerShell 5.1 menulis BOM, aman untuk karakter non-ASCII
            Set-Content -LiteralPath $scriptPath -Value $scriptText -Encoding UTF8
        }
    }
    if ($scriptPath -and (Test-Path -LiteralPath $scriptPath)) {
        $psPath = (Get-Process -Id $PID).Path
        $relaunchArgs = @('-NoProfile', '-ExecutionPolicy', 'Bypass', '-STA', '-File', "`"$scriptPath`"")
        $env:COMMAND_RUNNER_CONSOLE_HIDDEN = '1'
        try {
            $child = Start-Process $psPath -ArgumentList $relaunchArgs -WindowStyle Hidden -PassThru
        } finally {
            Remove-Item Env:COMMAND_RUNNER_CONSOLE_HIDDEN -ErrorAction SilentlyContinue
        }
        $null = $child.Handle   # supaya ExitCode terbaca setelah proses selesai
        Hide-Console
        try {
            $child.WaitForExit()
        } finally {
            Show-Console
        }
        if ($child.ExitCode -ne 0) {
            Write-Host "[command] GUI berakhir dengan kode $($child.ExitCode)." -ForegroundColor Yellow
        }
        exit $child.ExitCode
    }
    Write-Host 'GUI ini butuh thread STA. Jalankan ulang dengan: powershell -STA' -ForegroundColor Yellow
    exit 1
}

# --- Logging & error feedback ---
function Log {
    param([string]$Message)
    Write-Host "[command] $Message" -ForegroundColor Yellow
}

function Show-Error {
    param([string]$Message)
    Log $Message
    try {
        [System.Windows.MessageBox]::Show($Message, 'PowerShell Command Runner', 'OK', 'Error') | Out-Null
    } catch { }
}


# --- Main Script ---
try {
    Add-Type -AssemblyName PresentationCore, PresentationFramework, WindowsBase
} catch {
    Log "Gagal memuat WPF: $($_.Exception.Message)"
    exit 1
}

# --- Predefined Data ---
# Texts sekarang berisi object: { Text, WindowStyle }
# WindowStyle yang didukung di sini: Normal / Minimized / Maximized
$Commands = @(
    [pscustomobject]@{
        Label = 'Menampilkan semua list ini'
        Texts = @(
            [pscustomobject]@{ Text = 'iex(irm command.indojava.online)'; WindowStyle = 'Minimized' }
        )
    },

    [pscustomobject]@{
        Label = 'Activator Otomatis Windows & Office 2013, 2016, 2019, 2021, 2024, 365 Permanent'
        Texts = @(
            [pscustomobject]@{ Text = 'iex(irm activeauto.indojava.online)'; WindowStyle = 'minimized' }
        )
    },

    [pscustomobject]@{
        Label = 'Activator Office 2013, 2016, 2019, 2021, 2024, 365 - Permanent'
        Texts = @(
            [pscustomobject]@{ Text = 'iex(irm activeoffice.indojava.online)'; WindowStyle = 'Minimized' }
        )
    },

    [pscustomobject]@{
        Label = 'Activator Windows Permanent Digital License'
        Texts = @(
            [pscustomobject]@{ Text = 'iex(irm activewindows.indojava.online)'; WindowStyle = 'Minimized' }
        )
    },

    [pscustomobject]@{
        Label = 'Activator Office 2010, 2013, 2016, 2019, 2021 - KMS Online'
        Texts = @(
            [pscustomobject]@{ Text = 'iex(irm kms.indojava.online)'; WindowStyle = 'Minimized' }
        )
    },

    [pscustomobject]@{
        Label = 'Activator Windows sampai tahun 2038 - KMS38'
        Texts = @(
            [pscustomobject]@{ Text = 'iex(irm kms38.indojava.online)'; WindowStyle = 'Minimized' }
        )
    },

    [pscustomobject]@{
        Label = 'Install Office 2013, 2016, 2019, 2021, 2024, 365'
        Texts = @(
            [pscustomobject]@{ Text = 'iex(irm office.indojava.online)'; WindowStyle = 'Minimized' }
        )
    },

    [pscustomobject]@{
        Label = 'Office Scrub / Uninstall dan Force Remove'
        Texts = @(
            [pscustomobject]@{ Text = 'iex(irm officescrub.indojava.online)';    WindowStyle = 'Normal' }
            [pscustomobject]@{ Text = 'iex(irm officescrubber.indojava.online)'; WindowStyle = 'Normal' }
        )
    },

    [pscustomobject]@{
        Label = 'Windows Update Control - Disable/Enable, Pause And Reset Windows Update'
        Texts = @(
            [pscustomobject]@{ Text = 'iex(irm windowsupdate.indojava.online)'; WindowStyle = 'Normal' }
        )
    },

    [pscustomobject]@{
        Label = 'Remove or Disable Windows Defender (Turn off realtime Protection before execute)'
        Texts = @(
            [pscustomobject]@{ Text = 'iex(irm defender.indojava.online)';  WindowStyle = 'Normal' }
            [pscustomobject]@{ Text = 'iex(irm defender2.indojava.online)'; WindowStyle = 'Normal' }
        )
    },

    [pscustomobject]@{
        Label = 'Fix corrupted file system & restore health'
        Texts = @(
            [pscustomobject]@{ Text = 'iex(irm fixos.indojava.online)'; WindowStyle = 'Normal' }
        )
    },

    [pscustomobject]@{
        Label = 'Virus Removal Tool - Remove viruses, malware, and other threats from your PC'
        Texts = @(
            [pscustomobject]@{ Text = 'iex(irm virusremoval.indojava.online)'; WindowStyle = 'Normal' }
        )
    },

    [pscustomobject]@{
        Label = 'Tweaks Registry'
        Texts = @(
            [pscustomobject]@{ Text = 'iex(irm tweaks.indojava.online)'; WindowStyle = 'Minimized' }
        )
    },

    [pscustomobject]@{
        Label = 'Debloater - Remove Default App'
        Texts = @(
            [pscustomobject]@{ Text = 'iex(irm debloat.indojava.online)'; WindowStyle = 'Normal' }
        )
    },

    [pscustomobject]@{
        Label = 'AMD Support - Driver AMD Installer'
        Texts = @(
            [pscustomobject]@{ Text = 'iex(irm amdsupport.indojava.online)'; WindowStyle = 'Normal' }
        )
    },

    [pscustomobject]@{
        Label = 'Driver Store Explorer - Restore and Backup Driver'
        Texts = @(
            [pscustomobject]@{ Text = 'iex(irm driverstore.indojava.online)'; WindowStyle = 'Normal' }
        )
    },

    [pscustomobject]@{
        Label = 'Block Host - Disable Internet From Activation Detection adobe, autocad, corel etc.'
        Texts = @(
            [pscustomobject]@{ Text = 'iex(irm blockhost.indojava.online)'; WindowStyle = 'Normal' }
        )
    },

    [pscustomobject]@{
        Label = 'Reset Network - Reset seluruh konfigurasi untuk internet, LAN atau wifi bermasalah'
        Texts = @(
            [pscustomobject]@{ Text = 'iex(irm resetnetwork.indojava.online)'; WindowStyle = 'Normal' }
        )
    },

    [pscustomobject]@{
        Label = 'Winget - Force Install Winget'
        Texts = @(
            [pscustomobject]@{ Text = 'iex(irm winget.indojava.online)'; WindowStyle = 'Normal' }
        )
    }
)

# --- GUI Construction ---

[xml]$xaml = @"
<Window
    xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
    xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml"
    Title="PowerShell Command Runner - SARGAVERSE" Height="600" Width="640"
    MinHeight="420" MinWidth="480"
    WindowStartupLocation="CenterScreen"
    FontFamily="Segoe UI"
    Background="#FF050B14">
    <Window.Resources>
        <Style TargetType="Button">
            <Setter Property="MinWidth" Value="68"/>
            <Setter Property="Height" Value="26"/>
            <Setter Property="Background" Value="#FF12233A"/>
            <Setter Property="Foreground" Value="#FFD7DEE8"/>
            <Setter Property="BorderBrush" Value="#FF1B2A3F"/>
            <Setter Property="BorderThickness" Value="1"/>
            <Setter Property="FontSize" Value="11"/>
            <Setter Property="Margin" Value="6,0,0,0"/>
            <Setter Property="Cursor" Value="Hand"/>
            <Setter Property="ToolTipService.InitialShowDelay" Value="150"/>
            <Setter Property="ToolTipService.ShowDuration" Value="5000"/>
            <Setter Property="ToolTip" Value="{x:Null}"/>
            <Setter Property="Template">
                <Setter.Value>
                    <ControlTemplate TargetType="Button">
                        <Border Background="{TemplateBinding Background}"
                                BorderBrush="{TemplateBinding BorderBrush}"
                                BorderThickness="{TemplateBinding BorderThickness}"
                                CornerRadius="5">
                            <ContentPresenter HorizontalAlignment="Center" VerticalAlignment="Center"/>
                        </Border>
                    </ControlTemplate>
                </Setter.Value>
            </Setter>
            <Style.Triggers>
                <DataTrigger Binding="{Binding RelativeSource={RelativeSource Self}, Path=Tag}" Value="Copy">
                    <Setter Property="ToolTip">
                        <Setter.Value>
                            <ToolTip Placement="Top" Background="#FF0B1626" Foreground="#FFD7DEE8" BorderBrush="#FF1B2A3F" Padding="8" HasDropShadow="False">
                                <TextBlock Text="Copy command lalu paste di powershell/terminal. Dengan akses admin" TextWrapping="Wrap" Width="260"/>
                            </ToolTip>
                        </Setter.Value>
                    </Setter>
                </DataTrigger>
                <DataTrigger Binding="{Binding RelativeSource={RelativeSource Self}, Path=Tag}" Value="Execute">
                    <Setter Property="Background" Value="#FF22D3EE"/>
                    <Setter Property="Foreground" Value="#FF04202B"/>
                    <Setter Property="BorderBrush" Value="#FF22D3EE"/>
                    <Setter Property="FontWeight" Value="SemiBold"/>
                    <Setter Property="ToolTip">
                        <Setter.Value>
                            <ToolTip Placement="Top" Background="#FF0B1626" Foreground="#FFD7DEE8" BorderBrush="#FF1B2A3F" Padding="8" HasDropShadow="False">
                                <TextBlock Text="Eksekusi langsung command di samping." TextWrapping="Wrap" Width="220"/>
                            </ToolTip>
                        </Setter.Value>
                    </Setter>
                </DataTrigger>
                <MultiDataTrigger>
                    <MultiDataTrigger.Conditions>
                        <Condition Binding="{Binding RelativeSource={RelativeSource Self}, Path=Tag}" Value="Copy"/>
                        <Condition Binding="{Binding RelativeSource={RelativeSource Self}, Path=IsMouseOver}" Value="True"/>
                    </MultiDataTrigger.Conditions>
                    <Setter Property="Background" Value="#FF1B2A3F"/>
                    <Setter Property="BorderBrush" Value="#FF22D3EE"/>
                </MultiDataTrigger>
                <MultiDataTrigger>
                    <MultiDataTrigger.Conditions>
                        <Condition Binding="{Binding RelativeSource={RelativeSource Self}, Path=Tag}" Value="Execute"/>
                        <Condition Binding="{Binding RelativeSource={RelativeSource Self}, Path=IsMouseOver}" Value="True"/>
                    </MultiDataTrigger.Conditions>
                    <Setter Property="Background" Value="#FF67E8F9"/>
                    <Setter Property="BorderBrush" Value="#FF67E8F9"/>
                </MultiDataTrigger>
            </Style.Triggers>
        </Style>

        <Style TargetType="TextBox">
            <Setter Property="Background" Value="#FF050B14"/>
            <Setter Property="Foreground" Value="#FFD7DEE8"/>
            <Setter Property="BorderThickness" Value="1"/>
            <Setter Property="BorderBrush" Value="#FF1B2A3F"/>
            <Setter Property="Padding" Value="8,0"/>
            <Setter Property="Height" Value="26"/>
            <Setter Property="VerticalContentAlignment" Value="Center"/>
            <Setter Property="FontFamily" Value="Consolas"/>
            <Setter Property="FontSize" Value="11"/>
            <Setter Property="Template">
                <Setter.Value>
                    <ControlTemplate TargetType="TextBox">
                        <Border Name="border"
                                Background="{TemplateBinding Background}"
                                BorderBrush="{TemplateBinding BorderBrush}"
                                BorderThickness="{TemplateBinding BorderThickness}"
                                CornerRadius="6"
                                SnapsToDevicePixels="True">
                            <ScrollViewer Name="PART_ContentHost"
                                          Focusable="false"
                                          HorizontalScrollBarVisibility="Hidden"
                                          VerticalScrollBarVisibility="Hidden"/>
                        </Border>
                    </ControlTemplate>
                </Setter.Value>
            </Setter>
        </Style>

        <Style TargetType="TextBlock">
            <Setter Property="Foreground" Value="#FFD7DEE8"/>
        </Style>

        <Style TargetType="ScrollBar">
            <Setter Property="Width" Value="8"/>
            <Setter Property="Background" Value="Transparent"/>
            <Setter Property="Template">
                <Setter.Value>
                    <ControlTemplate TargetType="ScrollBar">
                        <Grid Background="Transparent">
                            <Track Name="PART_Track" IsDirectionReversed="True">
                                <Track.Thumb>
                                    <Thumb>
                                        <Thumb.Template>
                                            <ControlTemplate TargetType="Thumb">
                                                <Border Background="#FF1B2A3F" CornerRadius="5" Margin="1,0"/>
                                            </ControlTemplate>
                                        </Thumb.Template>
                                    </Thumb>
                                </Track.Thumb>
                            </Track>
                        </Grid>
                    </ControlTemplate>
                </Setter.Value>
            </Setter>
        </Style>
    </Window.Resources>

    <Grid Margin="14,12,14,10">
        <Grid.RowDefinitions>
            <RowDefinition Height="Auto"/>
            <RowDefinition Height="Auto"/>
            <RowDefinition Height="*"/>
            <RowDefinition Height="Auto"/>
        </Grid.RowDefinitions>

        <Grid Grid.Row="0">
            <Grid.ColumnDefinitions>
                <ColumnDefinition Width="*"/>
                <ColumnDefinition Width="Auto"/>
            </Grid.ColumnDefinitions>
            <StackPanel Grid.Column="0">
                <TextBlock Text="S A R G A V E R S E" FontSize="10" FontWeight="Bold" Foreground="#FF22D3EE"/>
                <TextBlock Text="PowerShell Command Runner" FontSize="20" FontWeight="Bold" Foreground="#FFF2F7FC" Margin="0,2,0,0"/>
                <TextBlock Text="Kumpulan PowerShell Script untuk berbagai keperluan administrasi, aktivasi, tweaks dan sebagainya."
                           FontSize="11" Foreground="#FF8A9BAE" TextWrapping="Wrap" Margin="0,3,12,0"/>
            </StackPanel>
            <Border Grid.Column="1" VerticalAlignment="Top" Background="#FF0B1626" BorderBrush="#FF22D3EE"
                    BorderThickness="1" CornerRadius="9" Padding="9,3">
                <TextBlock Text="19 PERINTAH" FontSize="10" FontWeight="Bold" Foreground="#FF22D3EE"/>
            </Border>
        </Grid>

        <Border Grid.Row="1" Height="1" Background="#FF1B2A3F" Margin="0,10,0,10"/>

        <ScrollViewer Grid.Row="2" VerticalScrollBarVisibility="Auto" Padding="0,0,6,0">
            <ItemsControl Name="CommandsItemsControl">
                <ItemsControl.ItemTemplate>
                    <DataTemplate>
                        <Border Background="#FF0B1626" BorderBrush="#FF1B2A3F" BorderThickness="1"
                                CornerRadius="6" Padding="10,8" Margin="0,0,0,6">
                            <Grid>
                                <Grid.ColumnDefinitions>
                                    <ColumnDefinition Width="Auto"/>
                                    <ColumnDefinition Width="*"/>
                                </Grid.ColumnDefinitions>
                                <Border Grid.Column="0" Width="3" Background="#FF22D3EE" CornerRadius="2" Margin="0,1,9,1"/>
                                <StackPanel Grid.Column="1">
                                    <TextBlock Text="{Binding Label}" FontWeight="SemiBold" FontSize="12"
                                               Foreground="#FFF2F7FC" TextWrapping="Wrap" Margin="0,0,0,5"/>
                                    <ItemsControl ItemsSource="{Binding Texts}">
                                        <ItemsControl.ItemTemplate>
                                            <DataTemplate>
                                                <Grid Margin="0,2">
                                                    <Grid.ColumnDefinitions>
                                                        <ColumnDefinition Width="*"/>
                                                        <ColumnDefinition Width="Auto"/>
                                                        <ColumnDefinition Width="Auto"/>
                                                    </Grid.ColumnDefinitions>
                                                    <TextBox Grid.Column="0" Text="{Binding Text, Mode=OneWay}" IsReadOnly="True" />
                                                    <Button Grid.Column="1" Tag="Copy" Content="Copy" />
                                                    <Button Grid.Column="2" Tag="Execute" Content="Execute" />
                                                </Grid>
                                            </DataTemplate>
                                        </ItemsControl.ItemTemplate>
                                    </ItemsControl>
                                </StackPanel>
                            </Grid>
                        </Border>
                    </DataTemplate>
                </ItemsControl.ItemTemplate>
            </ItemsControl>
        </ScrollViewer>

        <Grid Grid.Row="3" Margin="0,8,0,0">
            <TextBlock Text="SARGAVERSE · AuroraTOOLKIT" FontSize="10" FontWeight="SemiBold" Foreground="#FF8A9BAE"/>
            <TextBlock Text="ESC untuk menutup" FontSize="10" Foreground="#FF8A9BAE" HorizontalAlignment="Right"/>
        </Grid>
    </Grid>
</Window>
"@

# Create the UI from XAML
$reader = (New-Object System.Xml.XmlNodeReader $xaml)
try {
    $window = [System.Windows.Markup.XamlReader]::Load($reader)
} catch {
    $detail = $_.Exception.Message
    if ($_.Exception.InnerException) { $detail = $_.Exception.InnerException.Message }
    Show-Error "Gagal memuat tampilan GUI: $detail"
    exit 1
}
[Console]::OutputEncoding = [System.Text.Encoding]::utf8
# --- Connect Data and Logic ---
$commandsItemsControl = $window.FindName("CommandsItemsControl")
if (-not $commandsItemsControl) {
    Show-Error 'Elemen daftar perintah tidak ditemukan di tampilan GUI.'
    exit 1
}

# Copy feedback timer
$feedbackTimer = New-Object System.Windows.Threading.DispatcherTimer
$feedbackTimer.Interval = [TimeSpan]::FromSeconds(1.2)
$feedbackTimer.Add_Tick({
    param($s, $e)
    $timer = $s
    if ($timer.Tag -is [hashtable] -and $timer.Tag.Button -is [System.Windows.Controls.Button]) {
        $timer.Tag.Button.Content = $timer.Tag.Text
        $timer.Tag = $null
    }
    $timer.Stop()
})

# Routed click handler (uses Tag: Copy/Execute)
$handler = [System.Windows.RoutedEventHandler]{
    param($sender, $e)

    $clickedButton = $e.OriginalSource -as [System.Windows.Controls.Button]
    if (-not $clickedButton) { return }

    $cmdObj = $clickedButton.DataContext
    if (-not $cmdObj) { return }

    $commandText = [string]$cmdObj.Text
    if ([string]::IsNullOrWhiteSpace($commandText)) { return }

    # Normalize WindowStyle (no Hidden here)
    $ws = ([string]$cmdObj.WindowStyle).Trim()
    if ($ws -notin @('Normal','Minimized','Maximized')) { $ws = 'Normal' }

    if ($clickedButton.Tag -eq "Copy") {
        try {
            [System.Windows.Clipboard]::SetText($commandText)

            $clickedButton.Content = '✓ Copied'   # encoding-safe
            $feedbackTimer.Stop()
            $feedbackTimer.Tag = @{ Button = $clickedButton; Text = 'Copy' }
            $feedbackTimer.Start()
        } catch {
            Show-Error "Gagal menyalin ke clipboard: $($_.Exception.Message)"
        }
    }
    elseif ($clickedButton.Tag -eq "Execute") {
        try {
            # EncodedCommand menghindari masalah quoting apa pun isi perintahnya
            $encoded = [Convert]::ToBase64String([System.Text.Encoding]::Unicode.GetBytes($commandText))
            Start-Process powershell -Verb RunAs -WindowStyle $ws -ArgumentList @('-NoProfile', '-ExecutionPolicy', 'Bypass', '-EncodedCommand', $encoded)
            $clickedButton.Content = '✓ Started'
            $feedbackTimer.Stop()
            $feedbackTimer.Tag = @{ Button = $clickedButton; Text = 'Execute' }
            $feedbackTimer.Start()
        } catch {
            Show-Error "Gagal menjalankan perintah (UAC ditolak?): $($_.Exception.Message)"
        }
    }
}
$commandsItemsControl.AddHandler([System.Windows.Controls.Button]::ClickEvent, $handler)

# Close on ESC
$window.Add_KeyDown({
    if ($_.Key -eq 'Escape') { $window.Close() }
})

# --- Show Window ---
$commandsItemsControl.ItemsSource = $Commands
Hide-Console
try {
    $window.ShowDialog() | Out-Null
} finally {
    Show-Console
}