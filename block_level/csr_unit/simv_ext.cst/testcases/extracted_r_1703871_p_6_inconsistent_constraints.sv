class c_1703871_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'hd;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703871_6;
    c_1703871_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "00z1x100xz0x0zzz0110x11zz1zz1z00zxxxzxxzzxzzzxzxxzxzzxxxxzxxzxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
