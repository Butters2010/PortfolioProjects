/*

Cleaning Data in SQL Qeries

*/

Select *
From PortfolioProject3..NashvilleHousing

-------------------------------------------------------------------------------

-- Standardize Data Format

Select SaleDateConverted, CONVERT(Date, SaleDate)
From PortfolioProject3..NashvilleHousing

UPDATE PortfolioProject3..NashvilleHousing
SET SaleDate = CONVERT(Date, SaleDate)

ALTER TABLE PortfolioProject3..NashvilleHousing
ADD SaleDateConverted Date

UPDATE PortfolioProject3..NashvilleHousing
SET SaleDateConverted = CONVERT(Date, SaleDate)

--------------------------------------------------------------------------------

-- Populate Property Address data

Select *
From PortfolioProject3..NashvilleHousing
-- Where PropertyAddress is null
Order by ParcelID

Select a.ParcelID, a.PropertyAddress, b.ParcelID, b.PropertyAddress, ISNULL(a.PropertyAddress, b.PropertyAddress)
From PortfolioProject3..NashvilleHousing a
JOIN PortfolioProject3..NashvilleHousing b
	on a.ParcelID = b.ParcelID
	AND a.[UniqueID ] <> b.[UniqueID ]
Where a.PropertyAddress is null

UPDATE a
SET PropertyAddress = ISNULL(a.PropertyAddress, b.PropertyAddress)
From PortfolioProject3..NashvilleHousing a
JOIN PortfolioProject3..NashvilleHousing b
	on a.ParcelID = b.ParcelID
	AND a.[UniqueID ] <> b.[UniqueID ]


--------------------------------------------------------------------------------

-- Breaking out Address Into Individual Columns (Address, City, State)

Select PropertyAddress
From PortfolioProject3..NashvilleHousing
-- Where PropertyAddress is null
-- Order by ParcelID

SELECT
SUBSTRING(PropertyAddress, 1, CHARINDEX(',', PropertyAddress) -1) as Address,
SUBSTRING(PropertyAddress, CHARINDEX(',', PropertyAddress) +1/*, LEN(PropertyAddress)*/) as Address
From PortfolioProject3..NashvilleHousing

ALTER TABLE PortfolioProject3..NashvilleHousing
ADD PropertySplitAddress NVARCHAR(255) 

UPDATE PortfolioProject3..NashvilleHousing
SET PropertySplitAddress = SUBSTRING(PropertyAddress, 1, CHARINDEX(',', PropertyAddress) -1)

ALTER TABLE PortfolioProject3..NashvilleHousing
ADD PropertySplitCity NVARCHAR(255)

UPDATE PortfolioProject3..NashvilleHousing
SET PropertySplitCity = SUBSTRING(PropertyAddress, CHARINDEX(',', PropertyAddress) +1/*, LEN(PropertyAddress)*/)

SELECT *
From PortfolioProject3..NashvilleHousing



SELECT OwnerAddress
From PortfolioProject3..NashvilleHousing


Select
PARSENAME(REPLACE(OwnerAddress, ',', '.'), 3),
PARSENAME(REPLACE(OwnerAddress, ',', '.'), 2),
PARSENAME(REPLACE(OwnerAddress, ',', '.'), 1)
From PortfolioProject3..NashvilleHousing

ALTER TABLE PortfolioProject3..NashvilleHousing
ADD OwnerSplitAddress NVARCHAR(255) 

UPDATE PortfolioProject3..NashvilleHousing
SET OwnerSplitAddress = PARSENAME(REPLACE(OwnerAddress, ',', '.'), 3)

ALTER TABLE PortfolioProject3..NashvilleHousing
ADD OwnerSplitCity NVARCHAR(255)

UPDATE PortfolioProject3..NashvilleHousing
SET OwnerSplitCity = PARSENAME(REPLACE(OwnerAddress, ',', '.'), 2)

ALTER TABLE PortfolioProject3..NashvilleHousing
ADD OwnerSplitState NVARCHAR(255)

UPDATE PortfolioProject3..NashvilleHousing
SET OwnerSplitState = PARSENAME(REPLACE(OwnerAddress, ',', '.'), 1)

SELECT *
From PortfolioProject3..NashvilleHousing

--------------------------------------------------------------------------------

-- Change Y and N to Yes and No in "Sold as Vacant" field

SELECT DISTINCT(SoldAsVacant), COUNT(SoldAsVacant)
From PortfolioProject3..NashvilleHousing
Group by SoldAsVacant
Order by 2


Select SoldAsVacant,
Case When SoldAsVacant = 'Y' Then 'Yes'
	 When SoldAsVacant = 'N' Then 'No'
	 Else SoldAsVacant
	 End
From PortfolioProject3..NashvilleHousing


Update PortfolioProject3..NashvilleHousing
Set SoldAsVacant = Case When SoldAsVacant = 'Y' Then 'Yes'
				   When SoldAsVacant = 'N' Then 'No'
				   Else SoldAsVacant
				   End

--------------------------------------------------------------------------------

-- Remove Duplicates

With RowNumCTE AS (
SELECT *, 
	ROW_NUMBER() OVER(
	PARTITION BY ParcelID,
				 PropertyAddress,
				 SalePrice,
				 SaleDate,
				 LegalReference
				 ORDER BY 
					UniqueID
					) row_num
From PortfolioProject3..NashvilleHousing
-- Order by ParcelID
)
SELECT * -- Put 'DELETE' in-place once ready to remove rows.
From RowNumCTE
Where row_num > 1
Order by PropertyAddress

---------------------------------------------------------------------------------------------------

-- Delete Unused Columns

SELECT *
From PortfolioProject3..NashvilleHousing

ALTER TABLE PortfolioProject3..NashvilleHousing
DROP COLUMN OwnerAddress, TaxDistrict, PropertyAddress

ALTER TABLE PortfolioProject3..NashvilleHousing
DROP COLUMN SaleDate