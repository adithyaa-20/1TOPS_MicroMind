class c_379_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_379_5;
    c_379_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "110z1100xz11zxzx0xxzxzxx1zz1x1x1zxzxxxxxzzxxxzxzxxzxzzxzzxxxzxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
