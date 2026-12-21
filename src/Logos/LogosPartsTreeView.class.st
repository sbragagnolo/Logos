"
Tree of the parts and chapters of a book. The host panel supplies the roots (and the context menu); activating a chapter announces LogosChapterSelected on the view announcer together with the book of the tree.
"
Class {
	#name : 'LogosPartsTreeView',
	#superclass : 'SpPresenter',
	#instVars : [
		'treePresenter',
		'book'
	],
	#category : 'Logos-View',
	#package : 'Logos',
	#tag : 'View'
}

{ #category : 'accessing' }
LogosPartsTreeView >> book: aLogosBook [

	book := aLogosBook
]

{ #category : 'initialization' }
LogosPartsTreeView >> initializePresenters [
	"Instantiate the book structure tree and activate announce the selected chapter."

	treePresenter := self newEasyTreeListView
		                 addStyle: 'stTree';
		                 roots: #(  );
		                 children: [ :eachItem | eachItem treeChildren ];
		                 display: [ :eachItem | eachItem treeDisplayLabel ];
		                 whenSelectedItemChangedDo: [ :eachItem | eachItem ifNotNil: [ eachItem activateOn: self ] ];
		                 yourself.
	self layout: (SpBoxLayout newTopToBottom
			 add: treePresenter expand: true;
			 yourself)
]

{ #category : 'announcing' }
LogosPartsTreeView >> notifyChapterSelection: aLogosChapter [
	"Announce the selected chapter together with its book on the view announcer."

	self announcer announce: (LogosChapterSelected on: aLogosChapter book: book)
]

{ #category : 'updating' }
LogosPartsTreeView >> refreshShowingRoots: aCollection [
	"Reload the tree roots keeping the current selection."

	treePresenter updateRootsKeepingSelection: aCollection
]

{ #category : 'accessing' }
LogosPartsTreeView >> selectedItem [
	"Answer the tree item currently selected, or nil."

	^ treePresenter selectedItem
]

{ #category : 'updating' }
LogosPartsTreeView >> showRoots: aCollection [
	"Replace the plain roots of the tree."

	treePresenter roots: aCollection
]

{ #category : 'accessing' }
LogosPartsTreeView >> treeMenu: aMenuPresenter [
	"Install the context menu of the tree, built by the host panel."

	treePresenter contextMenu: aMenuPresenter
]

{ #category : 'accessing' }
LogosPartsTreeView >> treePresenter [

	^ treePresenter
]
