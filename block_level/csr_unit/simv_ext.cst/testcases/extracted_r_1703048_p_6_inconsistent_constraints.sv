class c_1703048_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1a;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703048_6;
    c_1703048_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zzx00x0zxz1xxx01zzxxzxx1x1z1xz01zzzxzzxzzxzzzzxxxzzzxxxxzzzzzxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
