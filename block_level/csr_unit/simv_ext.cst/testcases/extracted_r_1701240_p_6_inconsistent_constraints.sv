class c_1701240_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1a;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701240_6;
    c_1701240_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zz1011xz0x1x1z1z1z1zzzz1z1xx11z1zzxxzxxxxzxxxzzxxzzxxzzxzxzxzzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
