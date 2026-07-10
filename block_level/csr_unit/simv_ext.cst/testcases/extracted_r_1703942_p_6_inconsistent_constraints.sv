class c_1703942_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h13;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703942_6;
    c_1703942_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "01zx0x1z110zx00011z0101xz0x0z0zxxxxzxzxxxxzxxzzzxzzzzxzxzxxxxxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
