// Copied as-is from sp-flutter-new (lib/app/core/helpers/flutter_overlay_loader.dart).
// ignore_for_file: unused_field, avoid_print, unnecessary_new, unnecessary_import, empty_catches, prefer_const_constructors_in_immutables
import 'dart:async';

import 'package:dryclean_pe_customer/app/core/helpers/screen_size.dart';
import 'package:dryclean_pe_customer/app/core/helpers/ui_helpers.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

const defaultValue = 56.0;

class Loader extends StatelessWidget {
  static OverlayEntry? _currentLoader;
  // Many call sites run several sequential async steps, each wrapped in its
  // own show()/hide() pair for exception-safety, back to back for a single
  // logical operation (e.g. download, then OCR, then upload). Removing and
  // immediately recreating the OverlayEntry for the brief gap between each
  // pair's hide() and the next pair's show() is what made that look like
  // the loader was flickering/stuck rather than one smooth spinner — see
  // the grace window in hide() below.
  static Timer? _hideTimer;
  Loader._(this._progressIndicator, this._themeData);
  final Widget? _progressIndicator;
  final ThemeData? _themeData;

  static OverlayState? _overlayState;

  static void show(BuildContext context,
      {Widget? progressIndicator,

      /// Define your custom progress indicator if you want [optional]
      ThemeData? themeData,

      /// Define Theme [optional]
      Color? overlayColor,

      /// Define Overlay color [optional]
      double? overlayFromTop,

      /// overlayTop mean overlay start from Top margin. If you have custom appbar then will be custom appbar height here.
      double? overlayFromBottom,

      /// overlayFromBottom mean overlay end from Bottom margin.If you have custom BottomAppBar then will be custom BottomAppBar height here.
      bool isAppbarOverlay = false,

      /// isAppbarOverlay default false. By default overlay start from appbar. If haven't any AppBar then change to true.
      bool isBottomBarOverlay = true

      /// isBottomBarOverlay default true. If you don't want to overlap bottomAppbar then do false.
      }) {
    // A show() arriving while a just-requested hide() is still in its grace
    // window means another step of the same sequential operation needs the
    // loader again — cancel that pending removal instead of letting the
    // overlay flicker off and immediately back on.
    _hideTimer?.cancel();
    _hideTimer = null;
    _overlayState = Overlay.of(context);
    if (_currentLoader == null) {
      ///Create current Loader Entry
      _currentLoader = new OverlayEntry(builder: (context) {
        return Stack(
          children: <Widget>[
            SafeArea(
              child: Container(
                width: Screen.width(context),
                height: Screen.height(context),
                color: overlayColor ?? Color(0x99ffffff),
                // margin: EdgeInsets.only(top: !isAppbarOverlay ? overlayFromTop ?? defaultValue : 0.0, bottom: isBottomBarOverlay ? 0.0 : overlayFromBottom ?? defaultValue),
              ),
            ),
            Center(
                child: Loader._(
              progressIndicator,
              themeData,
            )),
          ],
        );
      });
      try {
        _overlayState?.insertAll([_currentLoader!]);
      } catch (e) {}
    }
  }

  static void hide() {
    // Don't remove the overlay immediately — give a brief grace window in
    // case the next step of the same operation calls show() again right
    // away (see show() above, which cancels this). Removing and recreating
    // the OverlayEntry for that gap is what made sequential loading steps
    // look like the loader was flickering/stuck instead of one continuous
    // spinner.
    _hideTimer?.cancel();
    _hideTimer = Timer(const Duration(milliseconds: 250), () {
      if (_currentLoader != null) {
        try {
          _currentLoader?.remove();
        } catch (e) {
          print(e.toString());
        } finally {
          _currentLoader = null;
        }
      }
      _hideTimer = null;
    });
  }

  // Independent of show()/hide() and their shared `_currentLoader`/`_overlayState`
  // statics: if any other show()/hide() pairing elsewhere in the app leaves that
  // static state stuck, it never blocks or is blocked by this one. Use when a
  // caller needs its own loader to reliably appear regardless of what else in the
  // app is doing with the shared Loader.
  static OverlayEntry? _independentLoader;
  static OverlayState? _independentOverlayState;

  static void showIndependent(BuildContext context,
      {Widget? progressIndicator, ThemeData? themeData, Color? overlayColor}) {
    print(
        '[LoaderDebug] showIndependent called, mounted=${context.mounted}, alreadyShown=${_independentLoader != null}');
    if (!context.mounted) {
      print('[LoaderDebug] showIndependent: context not mounted, aborting');
      return;
    }
    final OverlayState? overlayState = Overlay.maybeOf(context);
    if (overlayState == null) {
      print(
          '[LoaderDebug] showIndependent: no Overlay ancestor found, aborting');
      return;
    }
    _independentOverlayState = overlayState;
    if (_independentLoader == null) {
      _independentLoader = new OverlayEntry(builder: (context) {
        return Stack(
          children: <Widget>[
            SafeArea(
              child: Container(
                width: Screen.width(context),
                height: Screen.height(context),
                color: overlayColor ?? Color(0x99ffffff),
              ),
            ),
            Center(child: Loader._(progressIndicator, themeData)),
          ],
        );
      });
      try {
        _independentOverlayState?.insertAll([_independentLoader!]);
        print('[LoaderDebug] showIndependent: entry inserted');
      } catch (e) {
        print('[LoaderDebug] showIndependent: insertAll threw: $e');
        _independentLoader = null;
      }
    } else {
      print('[LoaderDebug] showIndependent: entry already up, skipping insert');
    }
  }

  static void hideIndependent() {
    print(
        '[LoaderDebug] hideIndependent called, hasEntry=${_independentLoader != null}');
    if (_independentLoader != null) {
      try {
        _independentLoader?.remove();
        print('[LoaderDebug] hideIndependent: entry removed');
      } catch (e) {
        print('[LoaderDebug] hideIndependent: remove threw: $e');
      } finally {
        _independentLoader = null;
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Center(
        child: Theme(
            data: _themeData ??
                Theme.of(context).copyWith(hintColor: UIHelper.secondaryColor),
            child: CircularProgressIndicator.adaptive()));
  }
  // @override
  // Widget build(BuildContext context) {
  //   return Center(
  //       child: Theme(data: _themeData ?? Theme.of(context).copyWith(accentColor: Colors.blue), child: _progressIndicator ?? CircularProgressIndicator()));
  // }
}
