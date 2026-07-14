class c_459_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_459_5;
    c_459_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xx11zz1xz100z0xz0zxx11z101000xxxxzzzzxxxxxzxxxzzxzxxzxzzxzzxzzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
