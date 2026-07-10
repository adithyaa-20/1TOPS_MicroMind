class c_1701993_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h12;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701993_6;
    c_1701993_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xz0xx11x11xzzzz0110x1z1xzzx11xxzzxxxzxxzxzxzzxzzzxxzxzxzxzzzzzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
