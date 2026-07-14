class c_131_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_131_5;
    c_131_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x11z11zz0z101x1xxzzzzz10x0111z0xxxzxxzxxxzzxxzzzxxxxxzxzzxzzxzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
