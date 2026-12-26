import 'package:flauncher/providers/network_service.dart';
import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:provider/provider.dart';

class NetworkWidget extends StatelessWidget
{
  const NetworkWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<NetworkService>(
      builder: (context, networkService, _) {
        IconData iconData;

        switch (networkService.networkType)
        {
          case NetworkType.Cellular:
            switch (networkService.cellularNetworkType)
            {
              case CellularNetworkType.Cdma || CellularNetworkType.Gsm || CellularNetworkType.Gprs:
                iconData = Symbols.g_mobiledata_rounded;

              case CellularNetworkType.Edge: iconData = Symbols.e_mobiledata_rounded;

              case CellularNetworkType.Hspa || CellularNetworkType.Hsdpa || CellularNetworkType.Hsupa:
                iconData = Symbols.h_mobiledata_rounded;

              case CellularNetworkType.Hspap: iconData = Symbols.h_plus_mobiledata_rounded;

              case CellularNetworkType.Umts || CellularNetworkType.TdScdma:
                iconData = Symbols.three_g_mobiledata_rounded; break;

              case CellularNetworkType.Lte: iconData = Symbols.four_g_mobiledata_rounded; break;
              case CellularNetworkType.Nr: iconData = Symbols.five_g_rounded;

              default: iconData = Symbols.question_mark_rounded; break;
            }
            break;
          case NetworkType.Wifi:
            int signalLevel = networkService.wirelessNetworkSignalLevel;
            if (signalLevel == 0) {
              iconData = Symbols.signal_wifi_0_bar_rounded;
            }
            else if (signalLevel == 1) {
              iconData = Symbols.network_wifi_1_bar_rounded;
            }
            else if (signalLevel == 2) {
              iconData = Symbols.network_wifi_2_bar_rounded;
            }
            else if (signalLevel == 3) {
              iconData = Symbols.network_wifi_3_bar_rounded;
            }
            else {
              iconData = Symbols.signal_wifi_4_bar_rounded;
            }
            break;
          case NetworkType.Vpn: iconData = Symbols.vpn_key_rounded; break;
          case NetworkType.Wired: iconData = Symbols.lan_rounded; break;
          case NetworkType.Unknown: iconData = Symbols.link_off_rounded; break;
        }

        return Icon(iconData,
          size: 24,
          shadows: const [
           Shadow(
             color: Colors.black54,
             offset: Offset(0, 2),
             blurRadius: 8
           )
          ]
        );
      }
    );
  }
}
