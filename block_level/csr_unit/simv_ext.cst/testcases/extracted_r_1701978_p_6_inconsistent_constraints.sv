class c_1701978_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'he;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701978_6;
    c_1701978_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1zx00zz11zxz111z1zzx1xzz1z00x01xzxzxxzxzzzxzxzzzxxxxzxzzzxxzzzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
