class c_1702196_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'hc;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702196_6;
    c_1702196_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z001zx1010z0x1zxzxx00001011z1100zzzzxxxxxxzxzxxzzzxxxxxxxzxzxxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
