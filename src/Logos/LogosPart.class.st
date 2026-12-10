"
I am a part of a Logos book: a titled group of chapters. I answer my chapters in treeChildren; activating me does nothing, only chapters notify the book view.
"
Class {
	#name : 'LogosPart',
	#superclass : 'LogosTreeItem',
	#instVars : [
		'chapters'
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

{ #category : 'initialization' }
LogosPart >> initialize [

	super initialize.
	chapters := OrderedCollection new
]

{ #category : 'tree' }
LogosPart >> treeChildren [

	^ chapters
]
