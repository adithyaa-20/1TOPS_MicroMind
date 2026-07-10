class c_1701005_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701005_6;
    c_1701005_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "001x101zz1x1z10z00x0x0100z01z0z1zzzxzxxxzxzxzzzzxzzzzzzzzxxzxzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
