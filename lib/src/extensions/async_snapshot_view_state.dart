import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:smart_state_view/src/enums/view_state.dart';
import 'package:smart_state_view/src/utils/empty_detection.dart';

/// Maps [AsyncSnapshot] connection state to [ViewState] without extra packages.
extension AsyncSnapshotViewStateX<T> on AsyncSnapshot<T> {
  /// Converts this snapshot to a [ViewState] for use with [StateView].
  ///
  /// A completed snapshot with null data maps to [ViewState.empty] by
  /// default. Set [treatEmptyAsEmpty] to false to keep it idle.
  ViewState toViewState({bool treatEmptyAsEmpty = true}) {
    if (connectionState == ConnectionState.waiting && !hasData) {
      return ViewState.loading;
    }
    if (hasError) {
      return ViewState.error;
    }
    if (treatEmptyAsEmpty &&
        (hasData || connectionState == ConnectionState.done) &&
        isDataEmpty(data)) {
      return ViewState.empty;
    }
    if (hasData) return ViewState.success;
    return ViewState.idle;
  }
}

/// Helpers for wiring [Future] and [Stream] results to [ViewState].
extension FutureViewStateX<T> on Future<T> {
  /// Runs this future and reports state transitions via [onState].
  Future<T?> watchState({
    required void Function(ViewState state, {T? data, Object? error}) onState,
  }) async {
    onState(ViewState.loading);
    final T result;
    try {
      result = await this;
    } catch (error) {
      onState(ViewState.error, error: error);
      return null;
    }
    onState(ViewState.success, data: result);
    return result;
  }
}
