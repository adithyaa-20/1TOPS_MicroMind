class c_1700265_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1a;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700265_6;
    c_1700265_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0xzx00xz1x1z011xzx1xz0zzxzzx0xx1zzzzxxxzxxxzzzzzxxzzzzzzxxzzzzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
