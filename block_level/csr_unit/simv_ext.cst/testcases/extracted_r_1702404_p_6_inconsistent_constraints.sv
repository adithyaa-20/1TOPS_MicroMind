class c_1702404_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h17;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702404_6;
    c_1702404_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x0xzx11x1z0xzzxz0zx11xx00zx01x11xxzzxxxxzxxxzzzzzxxxxxxzzxxzzxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
