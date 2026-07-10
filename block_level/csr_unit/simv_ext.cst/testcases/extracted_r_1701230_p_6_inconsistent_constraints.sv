class c_1701230_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h7;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701230_6;
    c_1701230_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xxxxxz11x11xxxx1x0zx01101x1zz01xxxzxzxzzzzzzxzxxxzzzxxxzzzzxxzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
