class c_202_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_202_5;
    c_202_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xxz0zxx110011x00z1000zx10z0z11zxxxxzxxzxzxxzzxzxzzzxxzxxxzxxzzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
