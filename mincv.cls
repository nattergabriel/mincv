% mincv.cls: A minimalistic CV class file
% Author: Gabriel Natter
% License: MIT License

\NeedsTeXFormat{LaTeX2e}
% define class version and requirements
\ProvidesClass{mincv}[2025/01/14 Customizable Minimal CV Class]

% default to sans-serif but allow serif option
\newif\if@sansfont
\@sansfonttrue
\DeclareOption{serif}{\@sansfontfalse}
\ProcessOptions\relax

% load base article class
\LoadClass[10pt, a4paper]{article}

% import required packages for layout and formatting
\RequirePackage[T1]{fontenc}
\RequirePackage{geometry}
\RequirePackage{hyperref}
\RequirePackage{titlesec}
\RequirePackage{fontawesome5}
\RequirePackage{graphicx}
\RequirePackage{ifthen}
\RequirePackage{xcolor}
\RequirePackage{etoolbox}
\RequirePackage{enumitem}

% apply helvetica font if sans-serif is enabled
\if@sansfont
    \RequirePackage[scaled=0.9]{helvet}
    \renewcommand{\familydefault}{\sfdefault}
\fi

% define custom spacing lengths for sections and lists
\newlength{\cvsectiontop}
\setlength{\cvsectiontop}{5pt}
\newlength{\cvsectionbottom}
\setlength{\cvsectionbottom}{8pt}
\newlength{\cvlistindent}
\setlength{\cvlistindent}{1.5cm}
\newlength{\cvroleindent}
\setlength{\cvroleindent}{0pt}
% extra space between an entry's title and its bullets
\newlength{\cvlisttop}
\setlength{\cvlisttop}{3pt}
% extra space after an entry, before the next one
\newlength{\cventryspace}
\setlength{\cventryspace}{10pt}
% extra space between roles within one cvcompany
\newlength{\cvrolespace}
\setlength{\cvrolespace}{6pt}

% set default colors
\definecolor{primarycolor}{HTML}{000000} 
\definecolor{textgray}{HTML}{3D3D3D}
\definecolor{urlcolor}{HTML}{1A5FB4}

% allow user to override color theme
\newcommand{\cvtheme}[2]{%
    \definecolor{primarycolor}{HTML}{#1}
    \definecolor{textgray}{HTML}{#2}
}

% allow user to override the link color
\newcommand{\cvurlcolor}[1]{\definecolor{urlcolor}{HTML}{#1}}

% configure page margins and remove headers
\geometry{
  left=0.5in,
  right=0.5in,
  top=0.4in,
  bottom=0.4in,
  noheadfoot
}
\pagestyle{empty}
\setlength{\parindent}{0pt}

% configure pdf metadata and link styles
\hypersetup{
    colorlinks=true,
    linkcolor=primarycolor,
    urlcolor=urlcolor,
    pdftitle={CV},
}

% initialize internal variables for header data
\newcommand{\@firstname}{}
\newcommand{\@lastname}{}
\newcommand{\@jobtitle}{}
\newcommand{\@location}{}
\newcommand{\@phone}{}
\newcommand{\@email}{}
\newcommand{\@github}{}
\newcommand{\@linkedin}{}
\newcommand{\@photo}{}

% expose commands to set user details
\newcommand{\cvname}[2]{\renewcommand{\@firstname}{#1}\renewcommand{\@lastname}{#2}}
\newcommand{\cvjob}[1]{\renewcommand{\@jobtitle}{#1}}
\newcommand{\cvlocation}[1]{\renewcommand{\@location}{#1}}
\newcommand{\cvphone}[1]{\renewcommand{\@phone}{#1}}
\newcommand{\cvemail}[1]{\renewcommand{\@email}{#1}}
\newcommand{\cvgithub}[1]{\renewcommand{\@github}{#1}}
\newcommand{\cvlinkedin}[1]{\renewcommand{\@linkedin}{#1}}
\newcommand{\cvphoto}[1]{\renewcommand{\@photo}{#1}}

% render header layout with optional photo
\newcommand{\makecvheader}{%
  \begin{center}
    % create text column
    \begin{minipage}[c]{0.86\textwidth}
      {\Huge\bfseries\color{textgray}\@firstname\ \color{primarycolor}\@lastname}\\[2pt]
      \ifdefempty{\@jobtitle}{}{{\Large\color{textgray}\@jobtitle}\\[2pt]}
      {\small\color{textgray}
       % conditionally render contact details and separators
       \ifdefempty{\@location}{}{\@location \hspace{0.5em}|\hspace{0.5em}}%
       \href{mailto:\@email}{\@email}%
       \ifdefempty{\@phone}{}{\hspace{0.5em}|\hspace{0.5em}\@phone}
      }\\[2pt]
      {\small
        \ifdefempty{\@github}{}{%
            \href{\@github}{\faGithub\ GitHub}\hspace{1em}%
        }%
        \ifdefempty{\@linkedin}{}{%
            \href{\@linkedin}{\faLinkedin\ LinkedIn}%
        }%
      }
    \end{minipage}%
    \hfill
    % create photo column if image is provided
    \begin{minipage}[c]{0.11\textwidth}
      \ifdefempty{\@photo}{}{%
        \includegraphics[width=\linewidth,clip,trim=0 0 0 0]{\@photo}%
      }%
    \end{minipage}
  \end{center}
  \vspace{-5pt}
}

% style section titles with underline and color
\titleformat{\section}
  {\Large\bfseries\color{primarycolor}\raggedright}
  {}{0em}{}
  [\titlerule]

% apply custom spacing defined earlier
\titlespacing{\section}{0pt}{\cvsectiontop}{\cvsectionbottom}

% configure tight list spacing and indentation
% (optional argument passes extra enumitem keys)
% spacing goes through the list options: lengths set after \begin{itemize} come too late
\newcommand{\entrybeforelist}[1][]{%
  \begin{itemize}[rightmargin=\cvlistindent,topsep=\cvlisttop,partopsep=0pt,itemsep=-0.3em,#1]%
}

% the list already ends with \cvlisttop, so only add the difference
\newcommand{\entryafterlist}{%
  \end{itemize}%
  \vspace{\dimexpr\cventryspace-\cvlisttop\relax}%
}

% define environment for simple dated entries
\newenvironment{cventryshort}[2]
{
  \noindent\textbf{#1} \hfill \textit{#2}%
  \entrybeforelist
}
{
  \entryafterlist
}

% define environment for detailed job or education entries
\newenvironment{cventry}[4]
{
  \noindent\textbf{#1} \hfill \textit{#4}\\
  {\noindent \color{textgray}#2 \hfill \textit{#3}} 
  \entrybeforelist
}
{
  \entryafterlist
}

% define environment for grouping several roles at one organization
% (Organization, Location); fill it with cvrole environments
\newif\if@cvlastrolelist
\newif\if@cvfirstrole
\newenvironment{cvcompany}[2]
{
  \global\@cvlastrolelistfalse
  \global\@cvfirstroletrue
  \noindent\textbf{#1} \hfill \textit{#2}\par\nopagebreak
}
{
  % a list already ends with \cvlisttop, a role without bullets does not
  \if@cvlastrolelist
    \vspace{\dimexpr\cventryspace-\cvlisttop\relax}%
  \else
    \vspace{\cventryspace}%
  \fi
}

% define a single role inside cvcompany (Title, Date)
% the bullet list is optional: leave the body empty to list only the title
\NewDocumentEnvironment{cvrole}{m m +b}
{%
  % keep the same gap between all roles, whether or not the previous one had bullets
  \if@cvfirstrole\else
    \if@cvlastrolelist
      \vspace{\dimexpr\cvrolespace-\cvlisttop\relax}%
    \else
      \vspace{\cvrolespace}%
    \fi
  \fi
  \global\@cvfirstrolefalse
  {\noindent\color{textgray}\hspace*{\cvroleindent}#1 \hfill \textit{#2}}%
  \ifblank{#3}
    {\par\global\@cvlastrolelistfalse}
    {%
      \entrybeforelist[leftmargin=\dimexpr\leftmargini+\cvroleindent\relax]
        #3
      \end{itemize}%
      \global\@cvlastrolelisttrue
    }%
}
{}

% define container for skill lists
\newenvironment{cvskills}
{
  \begin{itemize}
    \setlength\itemsep{0em}
    \setlength\parskip{0pt}
}
{
  \end{itemize}
}

% format individual skill categories
\newcommand{\cvskill}[2]
{
  \item \textbf{#1:} #2
}