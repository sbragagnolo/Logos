"
I am a chapter of a Logos book: a title and the plain markdown text of the chapter. When activated in the book view I ask the view to announce me so the editor loads my text.
"
Class {
	#name : 'LogosChapter',
	#superclass : 'LogosTreeItem',
	#instVars : [
		'text',
		'includeForExport'
	],
	#category : 'Logos-Model',
	#package : 'Logos',
	#tag : 'Model'
}

{ #category : 'activation' }
LogosChapter >> activateOn: aLogosBookView [
	"Let the book view know this chapter was selected in the tree, so the editor panel can load my text."

	aLogosBookView notifyChapterSelection: self
]

{ #category : 'exporting' }
LogosChapter >> includeForExport [

	^ includeForExport
]

{ #category : 'exporting' }
LogosChapter >> includeForExport: aBoolean [

	includeForExport := aBoolean
]

{ #category : 'exporting' }
LogosChapter >> initialize [

	super initialize.
	text := ''.
	includeForExport := true.
]

{ #category : 'accessing' }
LogosChapter >> markdownContent [

	"The single markdown document of a chapter is its text."

	^ text

]

{ #category : 'accessing' }
LogosChapter >> markdownContent: aString [

	text := aString

]

{ #category : 'saving' }
LogosChapter >> persistUsing: aLogosBook [

	aLogosBook saveChapter: self

]

{ #category : 'accessing' }
LogosChapter >> text [

	^ text
]

{ #category : 'accessing' }
LogosChapter >> text: aString [

	text := aString
]

{ #category : 'exporting' }
LogosChapter >> toggleIncludeForExport [

	includeForExport := includeForExport not.
	^ includeForExport
]

{ #category : 'exporting' }
LogosChapter >> treeDisplayLabel [

	^ (self includeForExport
		ifTrue: [ '[x] ' ]
		ifFalse: [ '[  ] ' ]) , title
]
