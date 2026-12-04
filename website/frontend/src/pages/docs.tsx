
import {
  ArrowUpRight,
  BookOpen,
  CircleHelp,
  Compass,
  LayoutDashboard,
  LockKeyhole,
  Share2,
  HeartPulse,
  Download,
  Bluetooth,
  Upload,
} from "lucide-react"
import { Link } from "react-router-dom"
import type { ReactNode } from "react"

const sections = [
  { id: "getting-started", label: "Getting started", icon: BookOpen },
  { id: "core-purpose", label: "Core purpose", icon: HeartPulse },
  { id: "timelines", label: "Your lifelines", icon: LayoutDashboard },
  { id: "importing", label: "Importing data", icon: Download },
  { id: "data-discovery", label: "Data Discovery", icon: Bluetooth },
  { id: "templates", label: "Templates", icon: Compass },
  { id: "exporting", label: "Exporting data", icon: Upload },
  { id: "sharing", label: "Sharing", icon: Share2 },
  { id: "privacy", label: "Privacy & account", icon: LockKeyhole },
  { id: "faq", label: "FAQs", icon: CircleHelp },
]

const faqs = [
  {
    question: "What is a Lifeline?",
    answer:
      "A Lifeline is a customizable personal timeline that contains related records, such as songs you have listened to, books you have read, restaurants you have visited, or places you have traveled to. Each individual record is called a Life Point.",
  },
  {
    question: "Do I need an account to use Digital Lifelines?",
    answer:
      "You do not need a website account to create, record, import, or explore your personal timelines in the mobile app. A website account is used for community features such as publishing templates and managing your profile.",
  },
  {
    question: "What is the difference between a template and a timeline?",
    answer:
      "A template defines the structure of a timeline, including its name and the fields you want to record. A timeline contains that structure along with your actual personal records. Community templates are intended to be shared without personal entries.",
  },
  {
    question: "Which third-party services can I import data from?",
    answer:
      "Digital Lifelines supports selected data exports from Spotify, Goodreads, Uber, and DoorDash. You can also import location and date information from geotagged photos on your device.",
  },
  {
    question: "Does Digital Lifelines need an internet connection?",
    answer:
      "Core mobile features, including recording and viewing timelines, are designed to work locally. Data Discovery uses nearby Bluetooth communication. Website features and certain external services require an internet connection.",
  },
  {
    question: "Can Android and iOS users play together?",
    answer:
      "Yes. Digital Lifelines supports Bluetooth-based question and answer exchanges between Android and iOS devices. Enable Bluetooth, grant any required permissions, and agree on the same pair code with your partner.",
  },
  {
    question: "Are my personal timelines uploaded to the website?",
    answer:
      "Your personal timeline records are stored locally by the mobile app. The website is a separate platform for discovering and sharing template definitions. Publishing a template is not intended to publish the personal records associated with it.",
  },
  {
    question: "Does the photo import feature copy my photos?",
    answer:
      "No. The photo import feature uses available location and date metadata to create entries in your Places timeline. It is not intended to import, copy, or upload the original photos.",
  },
  {
    question: "Can I export my personal data?",
    answer:
      "Yes. Open the About section of the mobile app and select Export Data ZIP to Phone. The exported ZIP archive contains separate JSON files for your timelines, including their definitions and records.",
  },
  {
    question: "Does importing my data delete it from other companies?",
    answer:
      "No. Digital Lifelines gives you a way to maintain and explore your own copy of your data. Importing information does not delete the original records held by third-party services.",
  },
  {
    question: "How can I contribute to Digital Lifelines?",
    answer:
      "You can create community templates, suggest new Data Discovery questions, recommend additional data sources, report bugs, or contribute to the development of the project.",
  },
]

function DocsSection({
  id,
  title,
  children,
}: {
  id: string
  title: string
  children: ReactNode
}) {
  return (
    <section id={id} className="scroll-mt-24 border-t border-border pt-8">
      <h2 className="font-serif text-2xl font-semibold tracking-tight">
        {title}
      </h2>
      <div className="mt-3 space-y-3 leading-7 text-muted-foreground">
        {children}
      </div>
    </section>
  )
}

export default function Docs() {
  return (
    <div className="mx-auto max-w-7xl px-4 py-10 sm:px-6 lg:px-8">
      <div className="grid gap-10 lg:grid-cols-[220px_minmax(0,1fr)] lg:gap-16">
        <aside className="lg:sticky lg:top-24 lg:h-fit">
          <p className="px-3 text-xs font-semibold tracking-wider text-muted-foreground">
            Topics
          </p>

          <nav
            aria-label="Documentation sections"
            className="mt-3 flex gap-1 overflow-x-auto lg:flex-col"
          >
            {sections.map(({ id, label, icon: Icon }) => (
              <a
                key={id}
                href={`#${id}`}
                className="flex shrink-0 items-center gap-2.5 rounded-lg px-3 py-2 text-sm text-muted-foreground transition-colors hover:bg-secondary hover:text-foreground"
              >
                <Icon className="h-4 w-4" aria-hidden="true" />
                {label}
              </a>
            ))}
          </nav>
        </aside>

        <main className="min-w-0">
          <div className="max-w-3xl">
            <p className="text-sm font-medium text-primary">
              Digital Lifelines guide
            </p>

            <h1 className="mt-2 font-serif text-4xl font-bold tracking-tight sm:text-5xl">
              A guide to your lifelines
            </h1>

            <p className="mt-4 text-pretty text-lg leading-8 text-muted-foreground">
              Discover what your personal data can tell you about yourself
              and the people around you. Learn how to collect, explore,
              manage, and selectively share your data with Digital Lifelines.
            </p>

            <div className="mt-6 rounded-xl border border-border bg-card p-5">
              <p className="font-serif text-xl font-semibold text-foreground">
                A party game with a point to make about data privacy.
              </p>
              <p className="mt-2 text-sm leading-6 text-muted-foreground">
                Your data tells a story. Digital Lifelines helps you
                understand that story and discover what you have in common
                with others.
              </p>
            </div>
          </div>

          <div className="mt-12 max-w-3xl space-y-8">

            {/* Getting Started */}
            <DocsSection id="getting-started" title="Getting started">
              <p>
                Digital Lifelines consists of a mobile application for
                collecting and exploring personal data, and a website
                for discovering and sharing reusable timeline templates.
              </p>

              <h3 className="font-semibold text-foreground">
                Installing the mobile app
              </h3>

              <ol className="list-outside list-decimal space-y-2 pl-5">
                <li>
                  Visit the Digital Lifelines homepage and select the
                  application download option.
                </li>
                <li>
                  Choose Android or iOS and follow the installation
                  instructions. The iOS version is distributed through
                  TestFlight.
                </li>
                <li>
                  Open the app and explore your default lifelines.
                </li>
                <li>
                  Add your own records, import existing data, or
                  download a community template.
                </li>
                <li>
                  Try Data Discovery with someone nearby.
                </li>
              </ol>

              <p>
                You do not need a website account to use the core
                features of the mobile application.
              </p>

              <button
                type="button"
                onClick={() => window.dispatchEvent(new Event("open-app-popup"))}
                className="inline-flex cursor-pointer items-center gap-1 font-medium text-primary hover:underline"
              >
                Get the app
                <ArrowUpRight className="h-4 w-4" aria-hidden="true" />
              </button>
            </DocsSection>

            {/* Core Purpose */}
            <DocsSection id="core-purpose" title="Core purpose">
              <p>
                Every day, we generate digital records through the
                applications and services we use. Our listening history,
                food orders, travel activity, and other digital footprints
                can reveal a surprising amount about our lives.
              </p>

              <p>
                Companies often have access to this information, while
                individuals may not fully understand what their own data
                contains or what can be learned from it.
              </p>

              <p>
                Digital Lifelines was created to help people explore
                their personal data, understand its value, and think
                more carefully about how and with whom they share it.
              </p>

              <h3 className="font-semibold text-foreground">
                Our goals
              </h3>

              <ul className="list-outside list-disc space-y-2 pl-5">
                <li>
                  Help people understand their digital footprints.
                </li>
                <li>
                  Give users greater control over their personal records.
                </li>
                <li>
                  Encourage meaningful conversations about data privacy
                  and consent.
                </li>
                <li>
                  Discover shared interests and experiences through data.
                </li>
                <li>
                  Demonstrate how personal data can be used in positive
                  and social ways.
                </li>
              </ul>

              <h3 className="font-semibold text-foreground">
                Where it started
              </h3>

              <p>
                The original Digital Lifelines concept was proposed at
                Clarkson University in 2008. It explored the idea of
                recording different aspects of a person's life through
                customizable digital timelines.
              </p>

              <p>
                The current project revisits that idea using modern
                mobile and web technologies, with a greater emphasis
                on personal data ownership, privacy, and social discovery.
              </p>
            </DocsSection>

            {/* Lifelines */}
            <DocsSection id="timelines" title="Your lifelines">
              <p>
                A Lifeline is a collection of related personal records.
                Each record, called a Life Point, contains information
                about an experience, activity, or moment in your life.
              </p>

              <h3 className="font-semibold text-foreground">
                Default lifelines
              </h3>

              <div className="grid gap-3 sm:grid-cols-2">
                {[
                  {
                    name: "Favorite Restaurants",
                    description: "Track restaurants, meals, and ratings.",
                  },
                  {
                    name: "Books",
                    description: "Keep a record of your reading history.",
                  },
                  {
                    name: "Songs",
                    description: "Explore your music listening history.",
                  },
                  {
                    name: "Places",
                    description: "Record and explore places you have visited.",
                  },
                ].map(({ name, description }) => (
                  <div
                    key={name}
                    className="rounded-xl border border-border bg-card p-4"
                  >
                    <p className="font-semibold text-foreground">
                      {name}
                    </p>
                    <p className="mt-1 text-sm leading-6">
                      {description}
                    </p>
                  </div>
                ))}
              </div>

              <h3 className="font-semibold text-foreground">
                Creating your own lifeline
              </h3>

              <ol className="list-outside list-decimal space-y-2 pl-5">
                <li>Open the Lifelines page in the mobile app.</li>
                <li>Tap the plus button to create a new lifeline.</li>
                <li>Give your lifeline a name and define its fields.</li>
                <li>Save the lifeline.</li>
                <li>
                  Open the Record section to start adding Life Points.
                </li>
              </ol>

              <p>
                You can search your records, edit individual entries,
                mark important moments as favorites, and filter your
                timelines to explore the information you have collected.
              </p>
            </DocsSection>

            {/* Data Import */}
            <DocsSection id="importing" title="Importing your data">
              <p>
                You do not have to record everything manually.
                Digital Lifelines allows you to import supported data
                files from services you already use and organize them
                into personal timelines.
              </p>

              <h3 className="font-semibold text-foreground">
                Supported data sources
              </h3>

              <div className="overflow-x-auto rounded-xl border border-border">
                <table className="w-full text-left text-sm">
                  <thead className="bg-secondary text-foreground">
                    <tr>
                      <th className="px-4 py-3 font-semibold">
                        Service
                      </th>
                      <th className="px-4 py-3 font-semibold">
                        Data
                      </th>
                      <th className="px-4 py-3 font-semibold">
                        Format
                      </th>
                    </tr>
                  </thead>

                  <tbody className="divide-y divide-border">
                    {[
                      ["Spotify", "Listening history and playlists", "JSON"],
                      ["Goodreads", "Books and reading history", "CSV / JSON"],
                      ["Uber", "Ride history and food orders", "CSV"],
                      ["DoorDash", "Restaurant orders", "CSV"],
                      ["Photos", "Location and date metadata", "Photo library"],
                    ].map(([service, data, format]) => (
                      <tr key={service}>
                        <td className="px-4 py-3 font-medium text-foreground">
                          {service}
                        </td>
                        <td className="px-4 py-3">{data}</td>
                        <td className="px-4 py-3">{format}</td>
                      </tr>
                    ))}
                  </tbody>
                </table>
              </div>

              <h3 className="font-semibold text-foreground">
                Importing third-party data
              </h3>

              <ol className="list-outside list-decimal space-y-2 pl-5">
                <li>
                  Request or download a supported data export from
                  the service you use.
                </li>
                <li>
                  Save the exported file on your mobile device.
                </li>
                <li>
                  Open Digital Lifelines and navigate to About.
                </li>
                <li>
                  Select Import from Third-Party Apps.
                </li>
                <li>
                  Choose the appropriate service and select your file.
                </li>
                <li>
                  Review the imported records in your Lifelines page.
                </li>
              </ol>

              <p>
                Imported records are converted into the Digital Lifelines
                format and organized into matching timelines.
                The app includes duplicate detection to help reduce
                repeated records when importing data.
              </p>

              <h3 className="font-semibold text-foreground">
                Importing places from photos
              </h3>

              <p>
                Photos often contain information about where and when
                they were taken. Digital Lifelines can use this metadata
                to build your Places timeline.
              </p>

              <p>
                Navigate to About and select Import Places from Photos.
                Grant the required photo permissions to begin importing.
                Only available location and date information is used
                to create location records, rather than importing the
                original images.
              </p>

              <div className="rounded-lg border border-border bg-secondary/40 p-4 text-sm">
                Importing your data does not remove or modify the
                original information stored by third-party services.
                It creates a copy that you can manage and explore.
              </div>
            </DocsSection>

            {/* Data Discovery */}
            <DocsSection id="data-discovery" title="Data Discovery">
              <p className="font-serif text-xl font-semibold text-foreground">
                One question. One yes. One real answer.
              </p>

              <p>
                Data Discovery is the interactive party game at the
                heart of Digital Lifelines. It allows you to connect
                with someone nearby, ask questions about your personal
                data, and discover things you might not otherwise know
                about each other.
              </p>

              <h3 className="font-semibold text-foreground">
                How it works
              </h3>

              <div className="grid gap-3 sm:grid-cols-3">
                {[
                  {
                    title: "Connect",
                    description:
                      "Pair with someone nearby using Bluetooth.",
                  },
                  {
                    title: "Ask",
                    description:
                      "Choose a question based on available lifelines.",
                  },
                  {
                    title: "Reveal",
                    description:
                      "Discover and compare answers from your data.",
                  },
                ].map(({ title, description }, index) => (
                  <div
                    key={title}
                    className="rounded-xl border border-border bg-card p-4"
                  >
                    <p className="text-sm font-medium text-primary">
                      Step {index + 1}
                    </p>
                    <p className="mt-1 font-semibold text-foreground">
                      {title}
                    </p>
                    <p className="mt-2 text-sm leading-6">
                      {description}
                    </p>
                  </div>
                ))}
              </div>

              <h3 className="font-semibold text-foreground">
                Playing with a partner
              </h3>

              <ol className="list-outside list-decimal space-y-2 pl-5">
                <li>
                  Enable Bluetooth on both devices.
                </li>
                <li>
                  Open Data Discovery and select Start discovering.
                </li>
                <li>
                  Choose the lifelines you are comfortable using.
                </li>
                <li>
                  Agree on a pair code between 0 and 255.
                </li>
                <li>
                  Enter the same code on both devices.
                </li>
                <li>
                  Choose questions, review requests, and exchange answers.
                </li>
              </ol>

              <h3 className="font-semibold text-foreground">
                Questions you can explore
              </h3>

              <ul className="list-outside list-disc space-y-2 pl-5">
                <li>
                  Which city appears most often in your Places timeline?
                </li>
                <li>
                  How many countries appear in your Places timeline?
                </li>
                <li>
                  Which recorded city is farthest from Potsdam?
                </li>
                <li>
                  What is the earliest city in your Places timeline?
                </li>
              </ul>

              <p>
                When enough information is available, the application
                can calculate answers directly from your local records.
                Available questions depend on the selected timelines
                and their data.
              </p>

              <h3 className="font-semibold text-foreground">
                Why consent matters
              </h3>

              <p>
                Data Discovery encourages you to decide which categories
                of information you are comfortable sharing before
                discovering what another person wants to know.
              </p>

              <p>
                The experience is designed around exchanging selected
                questions and answers rather than transferring your
                entire personal timeline database.
              </p>
            </DocsSection>

            {/* Templates */}
            <DocsSection id="templates" title="Community templates">
              <p>
                Templates provide a reusable structure for collecting
                a particular type of information. They define the fields
                that a timeline contains without requiring any existing
                personal records.
              </p>

              <p>
                For example, a restaurant template might contain fields
                for the restaurant name, address, rating, and favorite
                meal. A workout template might contain exercise names,
                sets, repetitions, and duration.
              </p>

              <h3 className="font-semibold text-foreground">
                Using an existing template
              </h3>

              <ol className="list-outside list-decimal space-y-2 pl-5">
                <li>
                  Visit the Explore page on the website.
                </li>
                <li>
                  Browse or search for a template that interests you.
                </li>
                <li>
                  Open the template to review its fields.
                </li>
                <li>
                  Download the JSON file to your mobile device.
                </li>
                <li>
                  Open About in the Digital Lifelines app.
                </li>
                <li>
                  Select Import JSON From File and choose the template.
                </li>
                <li>
                  Start adding your own Life Points.
                </li>
              </ol>

              <h3 className="font-semibold text-foreground">
                Creating a community template
              </h3>

              <p>
                Sign in to the website and open the Upload page.
                You can build a template from scratch or upload an
                existing compatible JSON file.
              </p>

              <p>
                Define a name, category, description, tags, and the
                fields you want the template to contain. Review the
                live preview before publishing it to the community.
                Published templates are intended to contain definitions,
                not private timeline entries.
              </p>

              <div className="flex flex-wrap gap-5">
                <Link
                  to="/explore"
                  className="inline-flex items-center gap-1 font-medium text-primary hover:underline"
                >
                  Browse templates
                  <ArrowUpRight className="h-4 w-4" aria-hidden="true" />
                </Link>

                <Link
                  to="/upload"
                  className="inline-flex items-center gap-1 font-medium text-primary hover:underline"
                >
                  Create a template
                  <ArrowUpRight className="h-4 w-4" aria-hidden="true" />
                </Link>
              </div>
            </DocsSection>

            {/* Exporting */}
            <DocsSection id="exporting" title="Exporting your data">
              <p>
                Your personal records should remain accessible to you.
                Digital Lifelines allows you to export your timelines
                in a portable JSON format.
              </p>

              <ol className="list-outside list-decimal space-y-2 pl-5">
                <li>Open the About section in the mobile app.</li>
                <li>Select Export Data ZIP to Phone.</li>
                <li>Save the generated ZIP archive to your device.</li>
                <li>
                  Extract the archive to access the individual JSON
                  files for your lifelines.
                </li>
              </ol>

              <p>
                Each JSON file contains a timeline's definition and
                its associated records. These files can be retained
                as personal backups or imported into a compatible
                version of Digital Lifelines.
              </p>

              <div className="rounded-lg border border-border bg-secondary/40 p-4 text-sm">
                Exported files may contain sensitive personal information.
                Review their contents before sending them to another
                person or storing them on an external service.
              </div>
            </DocsSection>

            {/* Sharing */}
            <DocsSection id="sharing" title="Sharing and contributing">
              <p>
                Digital Lifelines supports two different ways of
                sharing: contributing reusable timeline templates
                through the website and exchanging selected answers
                through Data Discovery in the mobile app.
              </p>

              <p>
                Sharing a template gives others a structure for
                collecting their own information. It is not intended
                to give them access to your personal records.
              </p>

              <h3 className="font-semibold text-foreground">
                Get involved
              </h3>

              <ul className="list-outside list-disc space-y-2 pl-5">
                <li>Create and publish useful timeline templates.</li>
                <li>Suggest new questions for Data Discovery.</li>
                <li>Recommend additional third-party data sources.</li>
                <li>Share feedback and report application issues.</li>
                <li>Contribute to the open-source project.</li>
              </ul>

              <div className="flex flex-wrap gap-5">
                <Link
                  to="/contact"
                  className="inline-flex items-center gap-1 font-medium text-primary hover:underline"
                >
                  Contact the team
                  <ArrowUpRight className="h-4 w-4" aria-hidden="true" />
                </Link>

                <a
                  href="https://github.com/jeannamatthews-classes/group-project-digital-lifelines"
                  target="_blank"
                  rel="noopener noreferrer"
                  className="inline-flex items-center gap-1 font-medium text-primary hover:underline"
                >
                  View GitHub repository
                  <ArrowUpRight className="h-4 w-4" aria-hidden="true" />
                </a>
              </div>
            </DocsSection>

            {/* Privacy */}
            <DocsSection id="privacy" title="Privacy & account">
              <p>
                Privacy and personal data ownership are central to
                the design of Digital Lifelines. The mobile app
                and website serve different purposes and handle
                different types of information.
              </p>

              <h3 className="font-semibold text-foreground">
                Mobile application
              </h3>

              <p>
                Your personal timelines are stored locally on your
                device using a local database. Core recording and
                browsing features do not require a cloud account.
              </p>

              <p>
                Data Discovery uses Bluetooth to exchange selected
                questions and answers with nearby participants.
                You choose which lifelines you are comfortable using.
              </p>

              <h3 className="font-semibold text-foreground">
                Website and community accounts
              </h3>

              <p>
                The website uses Supabase to manage accounts,
                user profiles, public templates, likes, and downloads.
                You can manage your published templates and profile
                information through your dashboard.
              </p>

              <p>
                Submitted public content and profile text may be checked
                using profanity filtering and an external moderation
                service. The website also includes analytics and
                performance monitoring integrations.
              </p>

              <h3 className="font-semibold text-foreground">
                Staying in control
              </h3>

              <ul className="list-outside list-disc space-y-2 pl-5">
                <li>
                  Review which timelines you select for Data Discovery.
                </li>
                <li>
                  Avoid publishing sensitive information in public
                  templates or profile fields.
                </li>
                <li>
                  Review exported files before sharing them.
                </li>
                <li>
                  Manage application permissions through your device
                  settings.
                </li>
                <li>
                  Protect access to your device and website account.
                </li>
              </ul>

              <p>
                Local storage reduces the need to upload personal
                records to a central service, but it does not guarantee
                protection against unauthorized device access.
              </p>

              <Link
                to="/dashboard"
                className="inline-flex items-center gap-1 font-medium text-primary hover:underline"
              >
                Manage your account
                <ArrowUpRight className="h-4 w-4" aria-hidden="true" />
              </Link>
            </DocsSection>

            {/* Frequently Asked Questions */}
            <DocsSection id="faq" title="Frequently asked questions">
              <div className="divide-y divide-border rounded-xl border border-border bg-card px-4">
                {faqs.map(({ question, answer }) => (
                  <details key={question} className="group py-4">
                    <summary className="flex cursor-pointer list-none items-center justify-between gap-4 font-medium text-foreground marker:hidden">
                      <span>{question}</span>

                      <span
                        aria-hidden="true"
                        className="shrink-0 text-muted-foreground transition-transform group-open:rotate-45"
                      >
                        +
                      </span>
                    </summary>

                    <p className="mt-3 text-sm leading-6 text-muted-foreground">
                      {answer}
                    </p>
                  </details>
                ))}
              </div>
            </DocsSection>

            {/* Contact */}
            <div className="rounded-xl border border-border bg-card p-6">
              <h2 className="font-serif text-xl font-semibold tracking-tight">
                Still have questions?
              </h2>

              <p className="mt-2 text-sm leading-6 text-muted-foreground">
                Have a question, an idea for a new feature, or something
                interesting you discovered using Digital Lifelines?
                We would love to hear from you.
              </p>

              <Link
                to="/contact"
                className="mt-4 inline-flex items-center gap-1 font-medium text-primary hover:underline"
              >
                Get in touch
                <ArrowUpRight className="h-4 w-4" aria-hidden="true" />
              </Link>
            </div>
          </div>
        </main>
      </div>
    </div>
  )
}
