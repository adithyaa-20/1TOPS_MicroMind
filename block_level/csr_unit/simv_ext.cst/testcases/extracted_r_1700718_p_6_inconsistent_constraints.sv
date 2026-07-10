class c_1700718_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'hf;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700718_6;
    c_1700718_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x0zz11x0z1x01xzzzxxx0110xzx11x11xxzxxxzzxxzzzxxzxxxxxxzxzxzxzzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
