
// ======================================
// FIELD NOTES - APPLICATION JAVASCRIPT
// ======================================

// AWS API Gateway endpoint
const API_URL =
    "https://kxa9pubt52.execute-api.us-east-1.amazonaws.com";

// HTML elements
const noteForm = document.getElementById("noteForm");
const titleInput = document.getElementById("title");
const contentInput = document.getElementById("content");

const notesContainer =
    document.getElementById("notesContainer");

const message =
    document.getElementById("message");

const saveButton =
    document.getElementById("saveButton");

const refreshButton =
    document.getElementById("refreshButton");

const searchInput =
    document.getElementById("searchNotes");

const noteCount =
    document.getElementById("noteCount");

// Store notes
let allNotes = [];


// ======================================
// SHOW MESSAGE
// ======================================

function showMessage(text, isError = false) {

    message.textContent = text;

    message.classList.toggle("error", isError);
}


// ======================================
// FORMAT DATE
// ======================================

function formatDate(value) {

    if (!value) return "";

    const date = new Date(value);

    if (Number.isNaN(date.getTime())) {
        return "";
    }

    return new Intl.DateTimeFormat(undefined, {
        dateStyle: "medium",
        timeStyle: "short"
    }).format(date);
}


// ======================================
// RENDER NOTES
// ======================================

function renderNotes() {

    const query = searchInput.value
        .trim()
        .toLowerCase();

    const filteredNotes = allNotes.filter(note => {

        const text =
            `${note.title || ""} ${note.content || ""}`;

        return text.toLowerCase().includes(query);
    });


    // Update note counter

    noteCount.textContent =
        `${allNotes.length} ${
            allNotes.length === 1 ? "note" : "notes"
        }`;


    // Clear previous notes

    notesContainer.replaceChildren();


    // Empty collection

    if (allNotes.length === 0) {

        const empty = document.createElement("div");

        empty.className = "empty-state";

        const icon = document.createElement("span");

        icon.className = "empty-icon";
        icon.textContent = "✳";

        const heading = document.createElement("strong");

        heading.textContent =
            "Your page is still blank.";

        const description = document.createElement("small");

        description.textContent =
            "Save your first thought and it will find a home here.";

        empty.append(icon, heading, description);

        notesContainer.appendChild(empty);

        return;
    }


    // No search results

    if (filteredNotes.length === 0) {

        const empty = document.createElement("div");

        empty.className = "empty-state";

        const heading = document.createElement("strong");

        heading.textContent = "No notes found.";

        const description = document.createElement("small");

        description.textContent =
            "Try another search term.";

        empty.append(heading, description);

        notesContainer.appendChild(empty);

        return;
    }


    // Create note cards

    filteredNotes.forEach((note, index) => {

        const card = document.createElement("article");

        card.className = "note-card";

        card.style.animationDelay =
            `${Math.min(index * 45, 270)}ms`;


        // Note title

        const heading = document.createElement("h3");

        heading.textContent =
            note.title || "Untitled note";


        // Note content

        const content = document.createElement("p");

        content.textContent =
            note.content || "";


        card.append(heading, content);


        // Note date

        const dateText = formatDate(note.created_at);

        if (dateText) {

            const date = document.createElement("time");

            date.className = "note-date";

            date.textContent = dateText;

            date.dateTime = note.created_at;

            card.appendChild(date);
        }


        notesContainer.appendChild(card);

    });

}


// ======================================
// LOAD NOTES FROM AWS
// ======================================

async function loadNotes() {

    refreshButton.disabled = true;

    notesContainer.setAttribute(
        "aria-busy",
        "true"
    );

    notesContainer.innerHTML = `
        <div class="loading-state">
            <span class="loader"></span>
            Gathering your notes...
        </div>
    `;


    try {

        const response = await fetch(
            `${API_URL}/notes`
        );


        if (!response.ok) {

            throw new Error(
                `Request failed: ${response.status}`
            );

        }


        const data = await response.json();


        allNotes = Array.isArray(data.notes)
            ? data.notes
            : [];


        renderNotes();


    } catch (error) {

        console.error(
            "Error loading notes:",
            error
        );


        notesContainer.innerHTML = `
            <div class="error-state">
                We couldn't load your notes.
                Check your connection and try refreshing.
            </div>
        `;


    } finally {

        refreshButton.disabled = false;

        notesContainer.setAttribute(
            "aria-busy",
            "false"
        );

    }

}


// ======================================
// CREATE NEW NOTE
// ======================================

noteForm.addEventListener(
    "submit",
    async (event) => {

        event.preventDefault();


        const title =
            titleInput.value.trim();

        const content =
            contentInput.value.trim();


        // Validate inputs

        if (!title || !content) {

            showMessage(
                "Please enter both title and content.",
                true
            );

            (!title ? titleInput : contentInput).focus();

            return;
        }


        // Disable save button

        saveButton.disabled = true;

        saveButton.innerHTML = `
            <span>Saving your note...</span>
            <span>↗</span>
        `;

        showMessage("");


        try {

            // Send note to AWS API

            const response = await fetch(
                `${API_URL}/notes`,
                {
                    method: "POST",

                    headers: {
                        "Content-Type": "application/json"
                    },

                    body: JSON.stringify({
                        title: title,
                        content: content
                    })
                }
            );


            let result = {};

            try {

                result = await response.json();

            } catch (_) {

                // Empty response is allowed.

            }


            if (!response.ok) {

                throw new Error(
                    result.message ||
                    "Could not save note."
                );

            }


            // Clear form

            noteForm.reset();


            // Show success message

            showMessage(
                "Your note was saved successfully!"
            );


            // Refresh notes collection

            await loadNotes();


        } catch (error) {

            console.error(
                "Error saving note:",
                error
            );

            showMessage(
                error.message ||
                "Something went wrong. Please try again.",
                true
            );


        } finally {

            // Enable save button

            saveButton.disabled = false;

            saveButton.innerHTML = `
                <span>Save note</span>
                <span>↗</span>
            `;

        }

    }
);


// ======================================
// REFRESH NOTES
// ======================================

refreshButton.addEventListener(
    "click",
    loadNotes
);


// ======================================
// SEARCH NOTES
// ======================================

searchInput.addEventListener(
    "input",
    renderNotes
);


// ======================================
// KEYBOARD SHORTCUT
// Press / to search
// ======================================

document.addEventListener(
    "keydown",
    (event) => {

        const target = event.target;

        const isTyping =
            target instanceof HTMLElement &&
            (
                target.isContentEditable ||
                ["INPUT", "TEXTAREA", "SELECT"]
                    .includes(target.tagName)
            );


        if (event.key === "/" && !isTyping) {

            event.preventDefault();

            searchInput.focus();

        }

    }
);


// ======================================
// INITIALIZE APPLICATION
// ======================================

loadNotes();
