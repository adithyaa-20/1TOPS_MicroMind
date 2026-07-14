class c_118_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_118_5;
    c_118_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0110zxzxx11x0x11zz1zx000zzzzzxxzxxzxzzxzzxzzzxzxxzxzzxzxzzxzzxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
