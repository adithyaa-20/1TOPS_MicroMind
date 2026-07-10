class c_1701358_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h5;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701358_6;
    c_1701358_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x0z1x0010xx1x101x10zz11z0z111x10xzzxzxxxzxzxxzzzzxxzxzzxzxzxxxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
