class c_1702417_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h18;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702417_6;
    c_1702417_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1x0x00z01z1x01xxx10xz1zx001110x0xxxxzxxxzxxxzzzxzxzxxzzxxxxzxxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
