class c_1704452_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'hf;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704452_6;
    c_1704452_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1010x0xx0zz00x0x00110z0z10zz1z1xxzzzxxxzxzzzxxzzxzxzxzzzxzxzxxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
