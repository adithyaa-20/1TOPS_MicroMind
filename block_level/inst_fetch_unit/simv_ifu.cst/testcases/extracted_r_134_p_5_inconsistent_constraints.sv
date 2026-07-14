class c_134_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_134_5;
    c_134_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "01x000xxx0zx11xzx00zx1xz0z1xzzz0zzzzzzzxxxzzzzzzxzxzxzxxxxxzxxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
