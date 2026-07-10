class c_1700930_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'he;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700930_6;
    c_1700930_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "10xzx1zxxx00z0xz0xzx10xzxx00001zzxxzzxxxxxxzzxzzzxzxzxxzzzzzxxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
