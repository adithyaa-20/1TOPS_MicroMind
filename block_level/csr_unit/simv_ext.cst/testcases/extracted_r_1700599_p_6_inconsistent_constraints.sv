class c_1700599_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'he;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700599_6;
    c_1700599_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z0z1111x00x10xxzx0zzxxxz1zx00x01xxzxzxxzxxzzxzzzxxzxzxxzxxxzzxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
