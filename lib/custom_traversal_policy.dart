import 'dart:math';

import 'package:flutter/material.dart';

/// This traversal policy manage the up and down direction to be totally
/// predictable.
/// Going up or down will always go to the next or previous row. All other
/// traversal policy try to be smart, and in some cases can skip rows when
/// going up or down.
class RowByRowTraversalPolicy extends FocusTraversalPolicy with DirectionalFocusTraversalPolicyMixin {
  @override
  Iterable<FocusNode> sortDescendants(Iterable<FocusNode> descendants, FocusNode currentNode) => descendants;

  @override
  bool inDirection(FocusNode currentNode, TraversalDirection direction) {
    List<FocusNode>? nodes = currentNode.nearestScope?.traversalDescendants.toList();
    if (nodes == null) {
      return super.inDirection(currentNode, direction);
    }

    NodeSearcher searcher = NodeSearcher(direction);
    List<CandidateNode> candidates = searcher.findCandidates(nodes, currentNode);
    if (candidates.isEmpty) {
      // Izquierda/Derecha nunca cambian de fila: al llegar al final de una
      // fila, el foco da la vuelta a la otra punta de esa misma fila. Solo
      // Arriba/Abajo cambian de categoría, para que la navegación horizontal
      // sea siempre predecible.
      if (direction == TraversalDirection.left || direction == TraversalDirection.right) {
        FocusNode? wrapped = searcher.findWrapAroundNode(nodes, currentNode);
        if (wrapped != null) {
          wrapped.requestFocus();
          return true;
        }
        // Fila de una sola tarjeta: no hay a dónde dar la vuelta. Antes esto
        // caía al comportamiento por defecto de Flutter, que podía saltar a
        // otra categoría; ahora el foco simplemente se queda donde está.
        return true;
      }
      return super.inDirection(currentNode, direction);
    }
    FocusNode nextNode = searcher.findBestFocusNode(candidates, currentNode);
    nextNode.requestFocus();
    return true;
  }
}

class NodeSearcher {
  final TraversalDirection directionToSearch;

  NodeSearcher(this.directionToSearch);

  /// should be called first
  List<CandidateNode> findCandidates(List<FocusNode> nodes, FocusNode from) {
    List<FocusNode> copy = List.from(nodes, growable: true);

    switch (directionToSearch) {
      case TraversalDirection.up:
        copy.removeWhere((element) => element.isBelowOrEquals(from));
        break;
      case TraversalDirection.down:
        copy.removeWhere((element) => element.isAboveOrEquals(from));
        break;
      case TraversalDirection.right:
        copy.removeWhere((element) => element.isLeftToOrEquals(from) || !element.isOnTheSameRow(from));
        break;
      case TraversalDirection.left:
        copy.removeWhere((element) => element.isRightToOrEquals(from) || !element.isOnTheSameRow(from));
        break;
    }

    if (directionToSearch == TraversalDirection.up || directionToSearch == TraversalDirection.down) {
      // La AppBar no se desplaza con la página: cuando el contenido se
      // desplaza lo suficiente (p.ej. al centrar verticalmente una tarjeta
      // recién enfocada), una fila como el banner destacado puede terminar
      // con una posición en pantalla por encima incluso de la propia AppBar,
      // aunque siga estando lógicamente más abajo. Comparar solo coordenadas
      // hacía que Arriba/Abajo "atravesaran" la AppBar antes de tiempo. Se
      // la trata como último recurso: solo se usa si no hay ningún otro
      // candidato por fuera de ella.
      final List<FocusNode> outsideAppBar = copy.where((element) => !_isInAppBar(element)).toList();
      if (outsideAppBar.isNotEmpty) {
        copy = outsideAppBar;
      }
    }

    return toCandidateNodes(copy);
  }

  static bool _isInAppBar(FocusNode node) {
    final BuildContext? context = node.context;
    return context != null && context.findAncestorWidgetOfExactType<AppBar>() != null;
  }

  FocusNode findBestFocusNode(List<CandidateNode> nodes, FocusNode from) {
    List<FocusNode> candidates = toFocusNodes(nodes);

    return candidates.reduce((bestNode, challenger) {
      if (directionToSearch == TraversalDirection.down && challenger.isAbove(bestNode)) {
        return challenger;
      } else if (directionToSearch == TraversalDirection.up && challenger.isBelow(bestNode)) {
        return challenger;
      } else if (directionToSearch == TraversalDirection.left && challenger.isRightTo(bestNode)) {
        return challenger;
      } else if (directionToSearch == TraversalDirection.right && challenger.isLeftTo(bestNode)) {
        return challenger;
      }
      // compute the element which is the closest horizontally
      if (challenger.isOnTheSameRow(bestNode) && challenger.distance(from) < bestNode.distance(from)) {
        return challenger;
      }
      return bestNode;
    });
  }

  /// Cuando Izquierda/Derecha se queda sin candidatos en la fila actual
  /// (está en el extremo), busca el nodo en la otra punta de esa misma
  /// fila para dar la vuelta en vez de saltar a otra categoría.
  FocusNode? findWrapAroundNode(List<FocusNode> nodes, FocusNode from) {
    List<FocusNode> sameRow = nodes.where((node) => node != from && node.isOnTheSameRow(from)).toList();
    if (sameRow.isEmpty) {
      return null;
    }

    switch (directionToSearch) {
      case TraversalDirection.right:
        return sameRow.reduce((a, b) => a.isLeftTo(b) ? a : b);
      case TraversalDirection.left:
        return sameRow.reduce((a, b) => a.isRightTo(b) ? a : b);
      default:
        return null;
    }
  }
}

/// An internal object to use the [NodeSearcher] class as expected
class CandidateNode {
  final FocusNode node;

  CandidateNode(this.node);
}

/// Some conversion utilities used internally
List<CandidateNode> toCandidateNodes(List<FocusNode> nodes) => nodes.map((e) => CandidateNode(e)).toList();

List<FocusNode> toFocusNodes(List<CandidateNode> nodes) => nodes.map((e) => e.node).toList();

/// A few extension methods to the [FocusNode] to be able to compare their
/// respective position easily.
extension Geometry on FocusNode {
  bool isBelow(FocusNode other) {
    return rect.center.dy.round() > other.rect.center.dy.round();
  }

  bool isBelowOrEquals(FocusNode other) {
    return rect.center.dy.round() >= other.rect.center.dy.round();
  }

  bool isRightTo(FocusNode other) {
    return rect.center.dx.round() > other.rect.center.dx.round();
  }

  bool isRightToOrEquals(FocusNode other) {
    return rect.center.dx.round() >= other.rect.center.dx.round();
  }

  bool isLeftTo(FocusNode other) {
    return rect.center.dx.round() < other.rect.center.dx.round();
  }

  bool isLeftToOrEquals(FocusNode other) {
    return rect.center.dx.round() <= other.rect.center.dx.round();
  }

  bool isAbove(FocusNode other) {
    return rect.center.dy.round() < other.rect.center.dy.round();
  }

  bool isAboveOrEquals(FocusNode other) {
    return rect.center.dy.round() <= other.rect.center.dy.round();
  }

  bool isOnTheSameRow(FocusNode other) {
    return rect.center.dy.round() == other.rect.center.dy.round();
  }

  double distance(FocusNode other) {
    return sqrt(pow(rect.center.dx.round() - other.rect.center.dx.round(), 2) +
        pow(rect.center.dy.round() - other.rect.center.dy.round(), 2));
  }
}
