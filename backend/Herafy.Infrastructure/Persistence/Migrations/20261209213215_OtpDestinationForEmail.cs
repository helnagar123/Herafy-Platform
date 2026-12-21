using Microsoft.EntityFrameworkCore.Migrations;

#nullable disable

namespace Herafy.Infrastructure.Persistence.Migrations
{
    /// <inheritdoc />
    public partial class OtpDestinationForEmail : Migration
    {
        /// <inheritdoc />
        protected override void Up(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.DropIndex(
                name: "IX_Otps_PhoneNumber_Purpose",
                table: "Otps");

            migrationBuilder.RenameColumn(
                name: "PhoneNumber",
                table: "Otps",
                newName: "Destination");

            migrationBuilder.AlterColumn<string>(
                name: "Destination",
                table: "Otps",
                type: "nvarchar(256)",
                maxLength: 256,
                nullable: false,
                oldClrType: typeof(string),
                oldType: "nvarchar(20)",
                oldMaxLength: 20);

            migrationBuilder.CreateIndex(
                name: "IX_Otps_Destination_Purpose",
                table: "Otps",
                columns: new[] { "Destination", "Purpose" });
        }

        /// <inheritdoc />
        protected override void Down(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.DropIndex(
                name: "IX_Otps_Destination_Purpose",
                table: "Otps");

            migrationBuilder.AlterColumn<string>(
                name: "Destination",
                table: "Otps",
                type: "nvarchar(20)",
                maxLength: 20,
                nullable: false,
                oldClrType: typeof(string),
                oldType: "nvarchar(256)",
                oldMaxLength: 256);

            migrationBuilder.RenameColumn(
                name: "Destination",
                table: "Otps",
                newName: "PhoneNumber");

            migrationBuilder.CreateIndex(
                name: "IX_Otps_PhoneNumber_Purpose",
                table: "Otps",
                columns: new[] { "PhoneNumber", "Purpose" });
        }
    }
}
