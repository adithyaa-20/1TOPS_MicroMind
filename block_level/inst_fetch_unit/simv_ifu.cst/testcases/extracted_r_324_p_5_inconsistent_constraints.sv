class c_324_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_324_5;
    c_324_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xzxxzx01zz1xz1zx10011xx01xxzz11xzzxxxzzxxzxxzxxxzxzxzzzzxxzzzzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
