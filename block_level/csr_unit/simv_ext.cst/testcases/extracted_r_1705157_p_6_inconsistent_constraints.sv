class c_1705157_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1c;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1705157_6;
    c_1705157_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0100zz1z01z0x011100x1z1xzx10x0z1zxzxxzzzzzxzxxxxzzxzzxxzxzxzzxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
