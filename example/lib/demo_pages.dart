import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:smart_state_view/smart_state_view.dart';

/// Gallery of [StateView] scenarios for manual QA.
class DemoGalleryPage extends StatefulWidget {
  const DemoGalleryPage({super.key});

  @override
  State<DemoGalleryPage> createState() => _DemoGalleryPageState();
}

class _DemoGalleryPageState extends State<DemoGalleryPage> {
  final _scenarios = <_DemoScenario>[
    _DemoScenario('Loading', ViewState.loading),
    _DemoScenario('Success', ViewState.success, data: ['One', 'Two']),
    _DemoScenario('Empty list', ViewState.success, data: <String>[]),
    _DemoScenario('Error', ViewState.error, error: Exception('demo')),
    _DemoScenario('Idle', ViewState.idle),
  ];

  int _index = 0;
  StateTransition _transition = StateTransition.fade;

  _DemoScenario get _current => _scenarios[_index];

  @override
  Widget build(BuildContext context) {
    final scenario = _current;
    return Column(
      children: [
        Expanded(
          child: StateView<List<String>>(
            state: scenario.state,
            data: scenario.data,
            error: scenario.error,
            transition: _transition,
            onRetry: () => setState(() => _index = 1),
            onRefresh: () async {
              await Future<void>.delayed(const Duration(milliseconds: 400));
            },
            loading: StateLoading.shimmer(),
            empty: StateEmpty.noSearchResults(),
            errorBuilder: (context, error) =>
                StateError.network(onRetry: () => setState(() => _index = 1)),
            builder: (context, items) => ListView.builder(
              itemCount: items.length,
              itemBuilder: (_, i) => ListTile(title: Text(items[i])),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(12),
          child: Wrap(
            spacing: 8,
            children: [
              for (var i = 0; i < _scenarios.length; i++)
                ChoiceChip(
                  label: Text(_scenarios[i].label),
                  selected: _index == i,
                  onSelected: (_) => setState(() => _index = i),
                ),
              DropdownButton<StateTransition>(
                value: _transition,
                onChanged: (v) => setState(() => _transition = v!),
                items: StateTransition.values
                    .map((e) => DropdownMenuItem(value: e, child: Text(e.name)))
                    .toList(),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _DemoScenario {
  _DemoScenario(this.label, this.state, {this.data, this.error});

  final String label;
  final ViewState state;
  final List<String>? data;
  final Object? error;
}

/// Overlay refresh demo.
class OverlayDemoPage extends StatefulWidget {
  const OverlayDemoPage({super.key});

  @override
  State<OverlayDemoPage> createState() => _OverlayDemoPageState();
}

class _OverlayDemoPageState extends State<OverlayDemoPage> {
  ViewState _state = ViewState.success;
  final _items = ['Alpha', 'Beta', 'Gamma'];

  Future<void> _refresh() async {
    setState(() => _state = ViewState.loading);
    await Future<void>.delayed(const Duration(milliseconds: 700));
    if (!mounted) {
      return;
    }
    setState(() {
      _items.add('Item ${_items.length + 1}');
      _state = ViewState.success;
    });
  }

  @override
  Widget build(BuildContext context) {
    return StateView<List<String>>(
      state: _state,
      data: List<String>.from(_items),
      overlayLoading: true,
      onRefresh: _refresh,
      builder: (context, data) => ListView.builder(
        itemCount: data.length,
        itemBuilder: (_, i) => ListTile(title: Text(data[i])),
      ),
    );
  }
}

/// Built-in empty and error catalog.
class BuiltinStatesPage extends StatelessWidget {
  const BuiltinStatesPage({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      children: [
        ListTile(
          title: const Text('StateEmpty.cart'),
          onTap: () => _open(context, StateEmpty.cart()),
        ),
        ListTile(
          title: const Text('StateError.server'),
          onTap: () => _open(context, const _ServerRetryDemo()),
        ),
        ListTile(
          title: const Text('StateLoading.pulse'),
          onTap: () => _open(context, StateLoading.pulse()),
        ),
      ],
    );
  }

  void _open(BuildContext context, Widget child) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (context) => Scaffold(appBar: AppBar(), body: child),
      ),
    );
  }
}

class _ServerRetryDemo extends StatefulWidget {
  const _ServerRetryDemo();

  @override
  State<_ServerRetryDemo> createState() => _ServerRetryDemoState();
}

class _ServerRetryDemoState extends State<_ServerRetryDemo> {
  bool _loading = false;
  bool _recovered = false;

  Future<void> _retry() async {
    if (_loading) return;
    setState(() => _loading = true);
    await Future<void>.delayed(const Duration(milliseconds: 700));
    if (!mounted) return;
    setState(() {
      _loading = false;
      _recovered = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const Center(child: CircularProgressIndicator());
    if (!_recovered) return StateError.server(onRetry: _retry);
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text('Simulated request succeeded'),
          TextButton(
            onPressed: () => setState(() => _recovered = false),
            child: const Text('Show error again'),
          ),
        ],
      ),
    );
  }
}
