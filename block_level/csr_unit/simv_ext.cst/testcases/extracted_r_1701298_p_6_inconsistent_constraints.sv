class c_1701298_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h3;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701298_6;
    c_1701298_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x11x1z1zxxz11z0xxx0x00100xx1zzzxxzxzxzxxxzxxxzxxxzzxzzxzxzxzxzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
