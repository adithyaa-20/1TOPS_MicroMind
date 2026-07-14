class c_106_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_106_5;
    c_106_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z11xxzz11x101z1x1x111xxxzz1xz0z1xzzxxxxzzzzxzxzzxxxzxzxxxxzxzzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
