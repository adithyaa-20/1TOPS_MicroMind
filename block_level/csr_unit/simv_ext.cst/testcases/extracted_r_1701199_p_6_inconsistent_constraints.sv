class c_1701199_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'hf;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701199_6;
    c_1701199_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zx01zxx0x0zxz0z1z01110x0zzzx01x1zxzxxxzzxzzxzzxzxxxzxxzzxxxzzxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
