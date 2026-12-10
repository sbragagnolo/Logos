"
I am the abstract tree node of the Logos model: a title plus my children answered by treeChildren. I carry the activation contract: activating me on a book view does nothing by default; only the chapter triggers the selection announcement.
"
Class {
	#name : 'LogosTreeItem',
	#superclass : 'Object',
	#instVars : [
		'title'
	],
	#category : 'Logos-Model',
	#package : 'Logos',
	#tag : 'Model'
}

{ #category : 'instance creation' }
LogosTreeItem class >> titled: aString [

	^ self new
		  title: aString;
		  yourself
]

{ #category : 'activation' }
LogosTreeItem >> activateOn: aLogosBookView [
	"Activating me does nothing by default: only the chapter triggers the selection announcement on the view."

	^ self
]

{ #category : 'displaying' }
LogosTreeItem >> displayName [
	"Answer the label a tree shows for me; by default my title."

	^ title

]

{ #category : 'initialization' }
LogosTreeItem >> initialize [

	super initialize.
	title := ''
]

{ #category : 'accessing' }
LogosTreeItem >> title [

	^ title
]

{ #category : 'accessing' }
LogosTreeItem >> title: aString [

	title := aString
]

{ #category : 'tree' }
LogosTreeItem >> treeChildren [
	"By default a tree node has no children."

	^ #(  )
]
