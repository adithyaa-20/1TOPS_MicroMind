class c_259_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_259_5;
    c_259_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "11zxx1011xx11xz0zxxzxxx10x0xzxx1zxxxzzzxzzxxxxzzzzzxzxzxzzzzzxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
