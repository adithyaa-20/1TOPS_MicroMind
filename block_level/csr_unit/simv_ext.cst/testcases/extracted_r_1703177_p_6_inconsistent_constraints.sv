class c_1703177_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h7;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703177_6;
    c_1703177_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x0z1101zz0010zz0z11x0xz000xxx1xzzzxzzxzzxzzzxxzxxzxxxxxzzxxxzzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
