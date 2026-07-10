class c_1704141_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h6;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704141_6;
    c_1704141_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z1xxzxzz10010z1x1x0zz1zz11zx110zzxxzxzzxzxxzxxxzzzxxzzzxzzzzzzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
