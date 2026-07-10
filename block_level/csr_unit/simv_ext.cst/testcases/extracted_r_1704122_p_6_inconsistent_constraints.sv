class c_1704122_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h9;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704122_6;
    c_1704122_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "01z00101z10x10x10zxx1z10xx1z1z01xzzxzzzxxzxzzxxxxxzzzzxxxxxxxzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
