class c_1702652_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h3;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702652_6;
    c_1702652_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z0zz101z0010z0xxxzxzz10xx01xz1xzzxzzzzxzzxzxzxxxxxzxzxzxzxxzxzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
