"
I am a part of a Logos book: a titled group of chapters. I answer my chapters in treeChildren; activating me does nothing, only chapters notify the book view.
"
Class {
	#name : 'LogosPart',
	#superclass : 'LogosTreeItem',
	#instVars : [
		'chapters',
		'includeForExport'
	],
	#category : 'Logos-Model',
	#package : 'Logos',
	#tag : 'Model'
}

{ #category : 'adding' }
LogosPart >> addChapter: aLogosChapter [

	chapters add: aLogosChapter
]

{ #category : 'accessing' }
LogosPart >> chapters [

	^ chapters
]

{ #category : 'exporting' }
LogosPart >> includeForExport [

	^ includeForExport
]

{ #category : 'exporting' }
LogosPart >> includeForExport: aBoolean [

	includeForExport := aBoolean
]

{ #category : 'exporting' }
LogosPart >> initialize [

	super initialize.
	chapters := OrderedCollection new.
	includeForExport := true.
]

{ #category : 'exporting' }
LogosPart >> toggleIncludeForExport [

	includeForExport := includeForExport not.
	^ includeForExport
]

{ #category : 'tree' }
LogosPart >> treeChildren [

	^ chapters
]

{ #category : 'exporting' }
LogosPart >> treeDisplayLabel [

	^ (self includeForExport
		ifTrue: [ '[x] ' ]
		ifFalse: [ '[  ] ' ]) , title
]
