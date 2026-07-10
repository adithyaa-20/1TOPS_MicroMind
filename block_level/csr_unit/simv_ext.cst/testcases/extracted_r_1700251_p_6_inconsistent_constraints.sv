class c_1700251_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1c;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700251_6;
    c_1700251_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0x1xxxzzzx1xx1zzzxz01010x1z0x110zxzzzxzzzzzxzzxxxzzxxzxxxzzxxzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
