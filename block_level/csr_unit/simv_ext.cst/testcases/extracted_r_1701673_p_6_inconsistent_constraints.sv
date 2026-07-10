class c_1701673_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h11;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701673_6;
    c_1701673_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0zx0zz100xxzz1x1001xz1z1010xxz01xzzxxzxxxxzzzxzxxzxxzxzzxxxxzzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
