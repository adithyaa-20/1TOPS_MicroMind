class c_1700889_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'he;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700889_6;
    c_1700889_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z0z1100x0xxz101zxz1z001z1zx0zxz1xzzxzzxxxxzxzzzzzzzzxxzzzzxxzxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
