class c_1703715_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1b;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703715_6;
    c_1703715_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "11zxzz0zzx001x111z1z0110x11xzzx1xxxzzxxzzxxxzzxxxzzzzxxxxzxzzxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
