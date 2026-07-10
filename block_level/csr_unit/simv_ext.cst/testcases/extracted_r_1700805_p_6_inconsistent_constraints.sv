class c_1700805_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'ha;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700805_6;
    c_1700805_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1xzz01x1xzx010x10z100x1x0z1110xxzzzzxxzzzxxzzzzxxzxzxxxzzzxxxzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
