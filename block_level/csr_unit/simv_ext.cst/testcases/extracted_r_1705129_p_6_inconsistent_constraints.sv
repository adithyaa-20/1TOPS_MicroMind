class c_1705129_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h12;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1705129_6;
    c_1705129_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0xx1z01x11zx1xz01xzz1z11zx0z1xx0zxzzzxzxzzzxzxxzzxxxzxxzzxxzzzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
