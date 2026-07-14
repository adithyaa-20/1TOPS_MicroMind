class c_286_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_286_5;
    c_286_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1x0z10xzzz0z111xx10x0111110x0xxzzxzzzzxxxxzxzxxzzxxxzzzzzxxxzxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
