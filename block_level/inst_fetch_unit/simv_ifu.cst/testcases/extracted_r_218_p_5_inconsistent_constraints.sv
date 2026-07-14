class c_218_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_218_5;
    c_218_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x11zx100100x010xx11xx1xzxzx11z0xzzxxxxzxxxxxzzzxxxxxzzzxxxzzxzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
