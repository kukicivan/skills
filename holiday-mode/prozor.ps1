# Prozor sa srcem: iskoci preko svega, ne uzima fokus, sam se zatvori poslije 15 sekundi.
# Poruka stize kao base64 (UTF-8), da kvacice prezive put iz WSL-a.
param([string]$Poruka, [string]$Zvuk, [int]$Sekundi = 15)
Add-Type -AssemblyName PresentationFramework, PresentationCore, WindowsBase
Add-Type @"
using System; using System.Runtime.InteropServices;
public class Stil { [DllImport("user32.dll")] public static extern int GetWindowLong(IntPtr h, int i);
[DllImport("user32.dll")] public static extern int SetWindowLong(IntPtr h, int i, int v); }
"@
$srce = "M50,92 C50,92 4,62 4,32 C4,15 17,4 30,4 C40,4 47,10 50,18 C53,10 60,4 70,4 C83,4 96,15 96,32 C96,62 50,92 50,92 Z"
[xml]$xaml = @"
<Window xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation" xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml"
  Title="Holiday mode" Width="560" Height="470" WindowStyle="None" AllowsTransparency="True" Background="Transparent" Opacity="0"
  Topmost="True" ShowActivated="False" ShowInTaskbar="False" ResizeMode="NoResize" WindowStartupLocation="CenterScreen">
  <Window.Triggers>
    <EventTrigger RoutedEvent="Window.Loaded"><BeginStoryboard><Storyboard>
      <DoubleAnimation Storyboard.TargetProperty="Opacity" To="1" Duration="0:0:0.25"/>
      <DoubleAnimation Storyboard.TargetName="Skok" Storyboard.TargetProperty="Y" From="60" To="0" Duration="0:0:0.6">
        <DoubleAnimation.EasingFunction><BackEase EasingMode="EaseOut" Amplitude="0.6"/></DoubleAnimation.EasingFunction></DoubleAnimation>
      <DoubleAnimation Storyboard.TargetName="Vrijeme" Storyboard.TargetProperty="ScaleX" To="0" Duration="0:0:$Sekundi"/>
      <DoubleAnimationUsingKeyFrames Storyboard.TargetName="Kuca" Storyboard.TargetProperty="ScaleX" RepeatBehavior="Forever" Duration="0:0:1.3">
        <EasingDoubleKeyFrame KeyTime="0:0:0" Value="1"/><EasingDoubleKeyFrame KeyTime="0:0:0.15" Value="1.13"/><EasingDoubleKeyFrame KeyTime="0:0:0.32" Value="1"/>
        <EasingDoubleKeyFrame KeyTime="0:0:0.47" Value="1.08"/><EasingDoubleKeyFrame KeyTime="0:0:0.75" Value="1"/></DoubleAnimationUsingKeyFrames>
      <DoubleAnimationUsingKeyFrames Storyboard.TargetName="Kuca" Storyboard.TargetProperty="ScaleY" RepeatBehavior="Forever" Duration="0:0:1.3">
        <EasingDoubleKeyFrame KeyTime="0:0:0" Value="1"/><EasingDoubleKeyFrame KeyTime="0:0:0.15" Value="1.13"/><EasingDoubleKeyFrame KeyTime="0:0:0.32" Value="1"/>
        <EasingDoubleKeyFrame KeyTime="0:0:0.47" Value="1.08"/><EasingDoubleKeyFrame KeyTime="0:0:0.75" Value="1"/></DoubleAnimationUsingKeyFrames>
    </Storyboard></BeginStoryboard></EventTrigger>
  </Window.Triggers>
  <Grid>
    <Grid.RenderTransform><TranslateTransform x:Name="Skok"/></Grid.RenderTransform>
    <Border Margin="50,110,50,40" CornerRadius="28">
      <Border.Background><LinearGradientBrush StartPoint="0,0" EndPoint="0,1"><GradientStop Color="#FFFFFF" Offset="0"/><GradientStop Color="#FFE4E6" Offset="1"/></LinearGradientBrush></Border.Background>
      <Border.Effect><DropShadowEffect BlurRadius="36" ShadowDepth="8" Direction="270" Opacity="0.35" Color="#7A1230"/></Border.Effect>
    </Border>
    <Canvas x:Name="Nebo" IsHitTestVisible="False"/>
    <Grid Margin="50,110,50,40">
      <StackPanel Margin="40,72,40,0">
        <TextBlock Text="Holiday mode" FontFamily="Segoe Print" FontWeight="Bold" FontSize="32" Foreground="#D3173A" HorizontalAlignment="Center"/>
        <TextBlock x:Name="Tekst" FontFamily="Segoe UI" FontSize="18" LineHeight="27" Foreground="#4A1E2C" TextWrapping="Wrap" TextAlignment="Center" Margin="0,8,0,20" MinHeight="54"/>
        <Button x:Name="Zatvori" HorizontalAlignment="Center" Cursor="Hand" Focusable="False">
          <Button.Template><ControlTemplate TargetType="Button">
            <Border x:Name="Podloga" Background="#D3173A" CornerRadius="22" Padding="30,10">
              <TextBlock Text="Va&#382;i, idem!" FontFamily="Segoe UI" FontWeight="SemiBold" FontSize="17" Foreground="White"/></Border>
            <ControlTemplate.Triggers><Trigger Property="IsMouseOver" Value="True"><Setter TargetName="Podloga" Property="Background" Value="#A90F2C"/></Trigger></ControlTemplate.Triggers>
          </ControlTemplate></Button.Template>
        </Button>
      </StackPanel>
      <Border Height="4" Width="120" CornerRadius="2" Background="#F2A3B0" VerticalAlignment="Bottom" Margin="0,0,0,14" RenderTransformOrigin="0.5,0.5">
        <Border.RenderTransform><ScaleTransform x:Name="Vrijeme"/></Border.RenderTransform></Border>
    </Grid>
    <Viewbox Width="136" Height="130" VerticalAlignment="Top" Margin="0,36,0,0" RenderTransformOrigin="0.5,0.55">
      <Viewbox.RenderTransform><ScaleTransform x:Name="Kuca"/></Viewbox.RenderTransform>
      <Canvas Width="100" Height="96">
        <Path Data="$srce"><Path.Fill><RadialGradientBrush GradientOrigin="0.3,0.25" Center="0.45,0.4" RadiusX="0.75" RadiusY="0.8">
          <GradientStop Color="#FF6B7F" Offset="0"/><GradientStop Color="#EE2145" Offset="0.55"/><GradientStop Color="#C20D33" Offset="1"/></RadialGradientBrush></Path.Fill>
          <Path.Effect><DropShadowEffect BlurRadius="10" ShadowDepth="3" Direction="270" Opacity="0.35" Color="#7A1230"/></Path.Effect></Path>
        <Ellipse Width="20" Height="12" Canvas.Left="17" Canvas.Top="15" Fill="#80FFFFFF" RenderTransformOrigin="0.5,0.5"><Ellipse.RenderTransform><RotateTransform Angle="-38"/></Ellipse.RenderTransform></Ellipse>
      </Canvas>
    </Viewbox>
  </Grid>
</Window>
"@
$w = [Windows.Markup.XamlReader]::Load((New-Object System.Xml.XmlNodeReader $xaml))
$w.FindName("Tekst").Text = [Text.Encoding]::UTF8.GetString([Convert]::FromBase64String($Poruka))
$w.FindName("Zatvori").Add_Click({ $w.Close() })

# Mala srca koja polete oko velikog kad prozor iskoci.
$nebo = $w.FindName("Nebo"); $boje = "#EE2145", "#FF8FA0", "#F9B233", "#FF6B7F"
foreach ($i in 0..13) {
  $s = New-Object Windows.Shapes.Path -Property @{ Data = [Windows.Media.Geometry]::Parse($srce); Stretch = "Uniform"; Width = 12 + ($i % 4) * 5; Opacity = 0
    Fill = [Windows.Media.BrushConverter]::new().ConvertFromString($boje[$i % 4]) }
  [Windows.Controls.Canvas]::SetLeft($s, 60 + $i * 32); [void]$nebo.Children.Add($s)
  $pocni = [TimeSpan]::FromMilliseconds(250 + (($i * 5) % 14) * 130); $traje = [Windows.Duration][TimeSpan]::FromSeconds(2.6)
  $gore = New-Object Windows.Media.Animation.DoubleAnimation -Property @{ From = 150 + ($i % 3) * 20; To = 5 + ($i % 5) * 9; Duration = $traje; BeginTime = $pocni }
  $sjaj = New-Object Windows.Media.Animation.DoubleAnimation -Property @{ From = 1; To = 0; Duration = $traje; BeginTime = $pocni }
  $s.BeginAnimation([Windows.Controls.Canvas]::TopProperty, $gore); $s.BeginAnimation([Windows.UIElement]::OpacityProperty, $sjaj)
}

# Ni klik na dugme ne uzima fokus programu u kojem se radi (WS_EX_NOACTIVATE), i nema ga u Alt+Tab (WS_EX_TOOLWINDOW).
$w.Add_SourceInitialized({ $h = (New-Object Windows.Interop.WindowInteropHelper $w).Handle
  [void][Stil]::SetWindowLong($h, -20, [Stil]::GetWindowLong($h, -20) -bor 0x08000000 -bor 0x80) })
$sat = New-Object Windows.Threading.DispatcherTimer -Property @{ Interval = [TimeSpan]::FromSeconds($Sekundi) }
$sat.Add_Tick({ $w.Close() }); $sat.Start()
if ($Zvuk) { try { (New-Object System.Media.SoundPlayer $Zvuk).Play() } catch {} }
[void]$w.ShowDialog()
