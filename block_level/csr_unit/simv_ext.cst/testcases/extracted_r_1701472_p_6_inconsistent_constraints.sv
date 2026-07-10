class c_1701472_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h15;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701472_6;
    c_1701472_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x1x0zx111111zx1x0zzzz0x1x0101z11xxzzzzxxzzzxxxxxxzzzzzxzxxxzxzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
