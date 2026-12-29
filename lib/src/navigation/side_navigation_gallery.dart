/// Gallery entry for [DabblerSideNavigation] (Web layout 1).
library;

import 'package:flutter/widgets.dart';

import '../gallery/gallery_entry.dart';
import '../gallery/gallery_specimen.dart';
import 'bottom_bar.dart';
import 'side_navigation.dart';

/// SideNavigation specimens.
const List<GalleryEntry> sideNavigationGalleryEntries = <GalleryEntry>[
  GalleryEntry(
    id: 'side-navigation',
    page: 'components/side-navigation',
    group: GalleryPurpose.navigation,
    title: 'SideNavigation — the rail and the menu',
    description:
        'The bottom bar on its side: icons only on a medium window, icon and '
        'name under the wordmark on a wide one.',
    builder: _sideNavigation,
  ),
];

const double _height = 460;

const List<DabblerNavigationItem> _items = <DabblerNavigationItem>[
  DabblerNavigationItem(id: 'home', icon: 'home-2', label: 'Home'),
  DabblerNavigationItem(id: 'venues', icon: 'location', label: 'Venues'),
  DabblerNavigationItem(id: 'play', icon: 'game', label: 'Play', unread: true),
  DabblerNavigationItem(id: 'classes', icon: 'calendar', label: 'Classes'),
];

Widget _sideNavigation(BuildContext context) => const GalleryStack(
  children: <Widget>[
    GallerySpecimen(
      label: 'rail, 80 wide (medium window)',
      child: SizedBox(height: _height, child: _Demo(extended: false)),
    ),
    GallerySpecimen(
      label: 'menu, 240 wide (wide window)',
      child: SizedBox(height: _height, child: _Demo(extended: true)),
    ),
  ],
);

class _Demo extends StatefulWidget {
  const _Demo({required this.extended});

  final bool extended;

  @override
  State<_Demo> createState() => _DemoState();
}

class _DemoState extends State<_Demo> {
  String _active = 'home';
  bool _open = false;

  @override
  Widget build(BuildContext context) => DabblerSideNavigation(
    extended: widget.extended,
    items: _items,
    active: _active,
    onSelect: (String id) => setState(() => _active = id),
    menuOpen: _open,
    onAction: (bool open) => setState(() => _open = open),
    onCreate: (_) => setState(() => _open = false),
  );
}
