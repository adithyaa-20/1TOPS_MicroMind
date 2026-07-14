class c_196_6;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:418)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_196_6;
    c_196_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "10zz1xzz0000z1z01xzzz1xxz1z0000zxzzzxzxxxxxxxzxxzzzzzzxxzzxxzzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
