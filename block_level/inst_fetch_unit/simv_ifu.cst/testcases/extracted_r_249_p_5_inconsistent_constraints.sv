class c_249_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_249_5;
    c_249_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "101xzz10101x1100zzz1xx1zx0zz1z1zxxxzzxzzzzxzzxzxzxxxzxxzxzzzxzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
