class c_377_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_377_5;
    c_377_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "010xx10zz1xx11x0011z11zx0101x1x0zxzzxxzzzzzxzzzzzxxzzzxxzxzxxxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
