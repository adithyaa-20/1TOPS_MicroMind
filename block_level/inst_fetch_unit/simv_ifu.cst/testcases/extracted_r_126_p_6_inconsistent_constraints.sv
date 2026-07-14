class c_126_6;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:418)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_126_6;
    c_126_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1x00xzx11xzzz0zzzz0z1010xz10x001xxzzxzxzzxxzzxzxxzxzxzzxxxzxxxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
