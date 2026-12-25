import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;

const email = 'aryan.trivedi.official@gmail.com';
const github = 'https://github.com/PearlGrell';
const resume = 'Aryan_Trivedi_Resume.pdf';

const links = [
  ('Resume', resume),
  ('GitHub', github),
  ('LinkedIn', 'https://www.linkedin.com/in/aryan-trivedi-lko/'),
  ('LeetCode', 'https://leetcode.com/u/PearlGrell/'),
  ('Instagram', 'https://www.instagram.com/aryan_.__/'),
  ('Discord', 'https://discord.com/users/1006841350223839342'),
];

const designs = [
  ('E-Cell', 'IIIT Ranchi club site', 'e_cell', 1728 / 1117,
    'https://www.figma.com/design/dzuleyvBTNbhS9BXXtkv4y/E-cell'),
  ('Annonify', 'Group chat', 'annonify', 1280 / 832,
    'https://www.figma.com/design/4AjGXuaH6dpzJcJbfliZEY/Annonify'),
  ('Coffee', 'Café Novelty, Salamanca', 'coffee', 1728 / 1090,
    'https://www.figma.com/design/yxoblOPiD4iYKLkskhGWwd/Coffee'),
  ('Competition', 'Film and event tickets', 'competition', 1236 / 1042,
    'https://www.figma.com/design/p8iL2hL4worPZAoEyZk8Z3/Competition'),
];

const awards = [
  ('Reliance Undergraduate Scholarship', '2024', null),
  ('Appinventiv Eduboost Scholarship', '2024', 'public/pdfs/appinventiv.pdf'),
  ('Internlay, winner', null, 'public/pdfs/internlay.pdf'),
  ('Valentine Me web contest, winner', null, 'public/pdfs/valentine-me.pdf'),
];

/// Where each named open source project lives.
const _projects = {
  'Brevity': 'yash159357/blyft',
  'TextEditingApp': 'may-tas/texteditingapp',
  'URHired': 'techierahul17/urhired',
  'Talawa Admin': 'palisadoesfoundation/talawa-admin',
  'Housify': 'naveenkumar30838/housify',
};

/// The numbers behind the GitHub profile. A job in PearlGrell/PearlGrell
/// refreshes them every night, so the page asks for that copy and falls back to
/// the one it was built with.
class Stats {
  Stats.parse(String source) : this._(jsonDecode(source) as Map<String, dynamic>);

  Stats._(Map<String, dynamic> j)
    : start = _day(j['start']),
      end = _day(j['end']),
      contributions = j['contributions'] as int,
      githubDays = (j['github'] as Map).cast<String, int>(),
      leetcodeDays = (j['leetcode'] as Map).cast<String, int>(),
      merged = [
        for (final e in ((j['open_source']['named'] as Map).cast<String, int>()).entries)
          (e.key, e.value),
      ]..sort((a, b) => b.$2.compareTo(a.$2)),
      moreProjects = j['open_source']['more_projects'] as int,
      morePrs = j['open_source']['more_prs'] as int;

  final DateTime start, end;
  final int contributions, moreProjects, morePrs;

  /// GitHub gives a level from 1 to 4, LeetCode a number of submissions.
  final Map<String, int> githubDays, leetcodeDays;
  final List<(String, int)> merged;

  int get mergedTotal => merged.fold(morePrs, (n, e) => n + e.$2);
  int get days => end.difference(start).inDays + 1;
  late final active = {
    for (var i = 0; i < days; i++)
      if (githubDays.containsKey(key(i)) || leetcodeDays.containsKey(key(i))) i,
  }.length;
  late final submissions = [
    for (var i = 0; i < days; i++) leetcodeDays[key(i)] ?? 0,
  ].fold(0, (a, b) => a + b);

  DateTime date(int i) => start.add(Duration(days: i));
  String key(int i) => date(i).toIso8601String().substring(0, 10);

  static DateTime _day(Object? s) => DateTime.parse('${s}T00:00:00Z');

  static Future<Stats> bundled() async =>
      Stats.parse(await rootBundle.loadString('assets/data/stats.json'));

  static Future<Stats?> latest() async {
    try {
      final r = await http
          .get(Uri.parse('https://raw.githubusercontent.com/PearlGrell/PearlGrell/main/stats/data.json'))
          .timeout(const Duration(seconds: 6));
      return r.statusCode == 200 ? Stats.parse(r.body) : null;
    } catch (_) {
      return null; // Offline or changed shape: the bundled numbers stand.
    }
  }
}

String mergedUrl([String? project]) {
  final repo = _projects[project];
  final q = repo == null
      ? 'is:pr author:PearlGrell is:merged -user:PearlGrell'
      : 'is:pr author:PearlGrell is:merged repo:$repo';
  return Uri.https('github.com', '/search', {'q': q, 'type': 'pullrequests'}).toString();
}

const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];

String thousands(int n) => n.toString().replaceAllMapped(
  RegExp(r'(\d)(?=(\d{3})+$)'), (m) => '${m[1]},');
