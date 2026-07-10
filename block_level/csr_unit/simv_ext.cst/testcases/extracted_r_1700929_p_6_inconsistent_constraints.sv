class c_1700929_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h4;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700929_6;
    c_1700929_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1101x1zz1xzxz01001zzx101xx10z0z1zxzxzxxzzxxzzzzzxzxxzxzzxxzzxzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
