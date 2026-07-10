class c_1703119_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1c;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703119_6;
    c_1703119_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z1xzzxx10z1x100xzz11010x0x0xx1zxzzxxxzxzxxzzxzzzxxxzzxzxzzzzzxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
