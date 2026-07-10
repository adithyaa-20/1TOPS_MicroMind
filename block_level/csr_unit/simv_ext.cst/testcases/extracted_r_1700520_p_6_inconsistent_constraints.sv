class c_1700520_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1a;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700520_6;
    c_1700520_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zzxz100zxxx00zx00xzzx1100101xz01xxzzxzzzxxzxzxxzzxxxzzxxzzxxzzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
